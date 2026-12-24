//format bytes


//////////////////////////////
//Dynamically loaded functions
//////////////////////////////


//takes any kdb object and returns the byte represention
objBytes:`returnBytesX 2:(`objBytes;1);                          //takes any kdb object and returns the byte represention

rawCount:`returnBytesX 2:(`rawCount;1);                         //need this to get the count of objects we don't think of having a count eg. lamdas


//takes a memory location an returns byte represenation of kdb object there
//CAREFUL: If no kdb object there the result is nonesense
//A bad memory location will cause a crash
objBytesAt:`returnBytesX 2:(`objBytesAt;1);

getAddress:`returnBytesX 2:(`getAddress;1);

//takes a memory location an returns the type of kdb object there
//same warnings above apply here
typeAt:`returnBytesX 2:(`typeAt;1);

//takes a memory location an returns the count of kdb object there
//same warnings above apply here
rawCountAt:`returnBytesX 2:(`rawCountAt;1);

symAt:`returnBytesX 2:(`symAt;1);

cstringAt:`returnBytesX 2:(`cstringAt;1);

bytesAt:`returnBytesX 2:(`bytesAt;2);


/////////////
//q functions
/////////////

//helper function to format a byte representaion of K object
fieldOffsets:{[t;n]
  r:0 1 2 3 4 8;  //all K objects share common header positions
  //complex datatypes
  if[any t=99 105;:r,16 24];
  if[any t=98 102 103, 106+til 6;:r];
  if[t within -76 -20;:r,16];    //enumerated symbol atom: index, then pointer to the domain name
  if[t within 20 76;:r,16+8*til n+1];    //enumerated symbol list: indices, then pointer to the domain name
  if[any t=77 100 104 112;:r,16+8*til n];
  if[t within 78 97;'`NYI];     //TODO these type

  //basic datatypes
  if[2=abs t;:r,16+16*til n];    //GUID atom is like a single element list
  $[1=signum t;
    [s:16+til[n]*      //uniform lists. Different cases for the 1,2,4,8 byte objects
      $[any t=1 4 10;
        1;
        any t=5;
        2;
        any t=6 8 13 14 17 18 19;
        4;
        8]];
    -1=signum t;       //atoms
      s:();
    s:16+til[n]*8      //mixed lists
  ];
  :r,s;
 };

BITWEIGHTS: -128 64 32 16 8 4 2 1;
byteToInt:{sum BITWEIGHTS * 0b vs first x};
bytesToInt:sv[0x0;] reverse ::;

//cut bytes b at offsets o. Ignores offsets past the end (mapped enumerated lists have no trailing domain pointer)
cutFields:{[o;b] (o where o<count b) cut b};

//formatting functions
formatBytes:{[x] cutFields[fieldOffsets[type x;rawCount x];objBytes x]};
fieldsToInts:{((byteToInt;bytesToInt) 1<count each x)@'x};
formatBytesAt:{[x] cutFields[fieldOffsets[typeAt x;rawCountAt x];objBytesAt x]};
