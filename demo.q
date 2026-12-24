/ demo.q - live demos for the "kdb+ Under the Hood" talk
//
/ Setup: put this file next to formatBytes.q and the compiled returnBytesX.so
/ (gcc -shared -fPIC returnBytesX.c -o returnBytesX.so), then:
//
/   q demo.q
/   go`atoms        / pick a demo (same order as the amber slides)
/   n[]             / print the next line as q) ... and run it
/   n[]             / ...repeat until "end of demo"
/   rest[]          / run whatever is left of the current demo
//
/ Demos: `atoms `lists `mem `inplace `syms `funcs `gc `crash
/ Every line is also in the lists below, so you can copy it and type it yourself.
/ Lines ending in ; are assignments: the ; is hidden and no result is printed.
//
/ ALWAYS run `crash last, in a throwaway session: it kills the process.
/ Memory numbers (.Q.w) are cleanest in a fresh session. If a delta looks odd, type that line by hand.

\l formatBytes.q

/ ---------------------------------------------------------------------------
/ Helpers used on the slides (on top of what formatBytes.q gives you)
/ ---------------------------------------------------------------------------
b:myVar:l:g:s:p:0;                         / create these names now so .Q.w deltas in `mem do not include q growing its table of globals
refc:{0x0 sv reverse (formatBytesAt x) 4}  / raw r field of the object at address x
u:{.Q.w[]`used}                             / bytes in use right now

/ formatBytes output fields: 0 m | 1 a | 2 t | 3 u | 4 r | 5.. payload
/ So (formatBytes x)2 is the type byte, (formatBytes x)3 the attribute byte.

/ ---------------------------------------------------------------------------
/ Stepper
/ ---------------------------------------------------------------------------
.demo.c:();
.demo.i:0;
go:{[d]
  .demo.c::D d; .demo.i::0;
  -1 "demo `",string[d],": ",string[count .demo.c]," lines. n[] to step, rest[] for the lot";
 };
n:{
  if[.demo.i>=count .demo.c; -1 "end of demo"; :(::)];
  s:.demo.c .demo.i; .demo.i+:1;
  -1 "q)",$[";"=last s;-1_s;s];
  r:@[value;s;{-2 "'",x;}];
  if[not r~(::); show r];
 };
rest:{while[.demo.i<count .demo.c; n[]]};

D:()!();

/ ---------------------------------------------------------------------------
/ DEMO 1: atoms, hex and endianness            (slide "Atoms, hex and endianness")
/ ---------------------------------------------------------------------------
D[`atoms]:(
  "-8!7j";                                  / 0x0100000011000000f90700000000000000 - IPC, not memory
  "objBytes 7j";                                 / 0x0080f900010000000700000000000000
  "formatBytes 7j";                         / m a t u | r | value
  "fieldsToInts formatBytes 7j";              / the same fields as numbers
  "\"j\"$0xf9";                             / 249 - read unsigned, wrong
  "byteToInt 0xf9";                             / -7 - long atom type
  "0x0 sv 0x0700000000000000";              / 504403158265495552 - sv reads big-endian
  "0x0 sv reverse 0x0700000000000000";      / 7
  "formatBytes 7i";                         / t = 0xfa = -6, payload 4 bytes
  "formatBytes 7h")                         / t = 0xfb = -5, payload 2 bytes

/ ---------------------------------------------------------------------------
/ DEMO 2: lists, pointers, symbols, tables     (slide "Lists, pointers, symbols and tables")
/ ---------------------------------------------------------------------------
D[`lists]:(
  "formatBytes 7 8h";                       / t=0x05, n=2, then 0x0700 0x0800
  "ml:(1 2;1;17 4);";
  "formatBytes ml";                         / t=0x00, n=3, then 3 pointers (fields 6 7 8)
  "p:(formatBytes ml)6;";                   / first pointer
  "formatBytesAt p";                       / follow it: the list 1 2
  "typeAt each (formatBytes ml)6 7 8";  / 7 -7 7h: list, atom, list
  "a:`testSymbol; b:`testSymbol;";
  "formatBytes each (a;b)";                 / t=0xf5 (-11), same 8-byte payload
  "(last formatBytes a)~last formatBytes b";        / 1b - interned
  "symAt last formatBytes a";   / `testSymbol
  "d:`c1`c2`c3!enlist each til 3;";
  "t:flip d; kt:1!t;";
  "formatBytes each (d;t;kt)";              / t = 0x63 0x62 0x63
  "formatBytesAt[last formatBytes t]~'formatBytes d";  / 11110111b - only r differs
  "symAt each 6_formatBytesAt (formatBytes d)6")  / `c1`c2`c3 straight from the keys' pointers

/ ---------------------------------------------------------------------------
/ DEMO 3: measuring memory                     (slide "Measuring memory with .Q.w[]")
/ ---------------------------------------------------------------------------
D[`mem]:(
  "delete t from `.;";                      / clear the table t left by demo 2
  "b:u[]; t:1 2 3; u[]-b";                  / 64  = 16 + 3*8 = 40, rounded up
  "b:u[]; myVar:(1;2;3h); u[]-b";           / 112 = 64 for the list + 3 atoms * 16
  "first each formatBytes each (t;myVar)";  / m bytes: 0x02 = 64-byte block
  "b:u[]; l:01b; u[]-b";                    / 32
  "count objBytes l";                            / 18 = 16 + 2 bools
  "p:getAddress l;";
  "b:u[]; l,:13?0b; u[]-b";                 / 0  - 31 bytes still fits
  "p~getAddress l";                         / 1b - same address
  "b:u[]; l,:2?0b; u[]-b";                  / 32 - 64-byte block in, 32-byte block freed
  "p~getAddress l";                         / 0b - it moved. Next: Question 2, guids vs strings (65534 lands both on a power of two)
  "b:u[]; g:65534?0Ng; u[]-b";              / 1048576 = 2 xexp 20 -> 16 per guid
  "b:u[]; s:16#'string 65534?0Ng; u[]-b";   / 2621376 = 2 xexp 19 for the pointers + 65534*32 -> 40 per string
  "2621376%1048576")                        / 2.5

/ ---------------------------------------------------------------------------
/ DEMO 4: reference counts, in place, copies, attributes   (slide "Reference counts, in place and copies")
/ ---------------------------------------------------------------------------
D[`inplace]:(
  "list1:1 2 3;";
  "p:getAddress list1;";
  "formatBytesAt p";                       / m=02 t=07 r=0, n=3, 1 2 3
  "@[`list1;1;1+];";
  "formatBytesAt p";                       / same address, now 1 3 3: in place
  "-16!list1";                              / 1i
  "list2:list1;";
  "-16!list1";                              / 2i - shared, no copy yet
  "refc p";                                 / raw r field: one less than -16!
  "@[`list1;1;1+];";
  "p~getAddress list1";                     / 0b - list1 was copied before the write
  "list2";                                  / 1 3 3 - untouched, still at p
  "x:til 10; p:getAddress x;";
  "(formatBytes x)3";                       / ,0x00 - no attribute
  "x:`s#x;";
  "(p~getAddress x;(formatBytes x)3)";      / expect same address, u = 0x01
  "x:`u#x;";
  "(p~getAddress x;(formatBytes x)3)")      / expect new address, u = 0x02

/ ---------------------------------------------------------------------------
/ DEMO 5: symbols that never die, and the one null   (slide "Symbols that never die, and the one null")
/ Change demoSym1 to a new name each rehearsal so syms visibly ticks up.
/ ---------------------------------------------------------------------------
D[`syms]:(
  ".Q.w[]`syms`symw";
  "a:`demoSym1; b:`demoSym1;";
  "p:last formatBytes a;";
  "p~last formatBytes b";                   / 1b
  "symAt p";                    / `demoSym1
  "delete a,b from `.;";
  ".Q.gc[]";
  "symAt p";                    / still `demoSym1
  ".Q.w[]`syms`symw";                       / has not gone down
  "type (::)";                              / 101h
  "n1:(::); n2:(::);";
  "(getAddress n1)~getAddress n2";          / 1b - one object
  "typeAt getAddress n1";       / 101h
  "bytesAt[getAddress n1;16]"; / the null's 16 raw bytes
  "-16!(::)";
  "n3:(::);";
  "-16!(::)")                               / higher than before

/ ---------------------------------------------------------------------------
/ DEMO 6 (deep dive): functions                (slide "Functions are K objects too")
/ ---------------------------------------------------------------------------
D[`funcs]:(
  "f:{x+y*17};";
  "formatBytes f";                          / t=0x64 (100), then pointers
  "value f";                                / bytecode, `x`y, ..., 17, ..., "{x+y*17}"
  "formatBytes[&]";                         / t=0x66 (102)
  "value[&]";                               / 5 in the paper
  "value[+]")                               / try a few: the index into the primitives

/ ---------------------------------------------------------------------------
/ DEMO 7 (deep dive): garbage collection       (slide "Freed isn't the same as given back")
/ Start q with -g 0 for the clearest result.
/ ---------------------------------------------------------------------------
D[`gc]:(
  ".Q.w[]`used`heap";
  "x:til 100000000; delete x from `.;";
  ".Q.w[]`used`heap";                       / used back down, heap still high
  ".Q.gc[]";                                / bytes handed back to the OS
  ".Q.w[]`used`heap")                       / heap down

/ ---------------------------------------------------------------------------
/ DEMO 8: FINALE - crashes q. Throwaway session only.  (slide "Reading memory you don't own")
/ ---------------------------------------------------------------------------
D[`crash]:enlist "formatBytesAt 0x005c009fa57f0089"

-1 "demo.q loaded. go`atoms then n[]. Demos: ",", " sv string key D;
