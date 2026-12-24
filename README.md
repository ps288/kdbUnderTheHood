# kdbUnderTheHood

A library with a mix of q and C code to inspect kdb data structures at byte level and visualise those data structures in memory.

# Requirements
* Must be used with kdb+ 4.0 or later (most recently tested on KDB-X 5.0)
* Must be used with 64 bit version of kdb+ (although a 32 bit version shouldn't be difficult to implement)
* The k.h header file is needed when compiling. A copy is included in this repo.

# Compiling

To compile the C library into a shared object run the following:
```bash
gcc -shared -fPIC returnBytesX.c -o returnBytesX.so
```

# To Run
Simply load the q file to get all the C functions dynamically loaded and some formatting functions.

```q
\l formatBytes.q
```

For example:

```q
q)formatBytes 1 2 3
,0x02                 / m - memory block size
,0x80                 / a - internal use
,0x07                 / t - type
,0x00                 / u - attribute
0x03000000            / r - reference count
0x0300000000000000    / n - number of elements
0x0100000000000000
0x0200000000000000
0x0300000000000000
```

# Functions

| Function | Description |
|---|---|
| `objBytes x` | raw bytes of an object |
| `formatBytes x` | the same bytes, split into the fields of the k0 struct |
| `fieldsToInts` | converts the output of `formatBytes` to integers |
| `getAddress x` | memory address of an object, as 8 bytes |
| `rawCount x` | the `n` field of an object |
| `objBytesAt p` | raw bytes of the object at address `p` |
| `formatBytesAt p` | the same bytes, split into the fields of the k0 struct |
| `typeAt p` | type of the object at address `p` |
| `rawCountAt p` | the `n` field of the object at address `p` |
| `symAt p` | the string at address `p`, as a symbol |
| `cstringAt p` | the string at address `p`, as bytes |
| `bytesAt[p;n]` | `n` raw bytes starting at address `p` |

> **WARNING**: functions ending in `At` read memory directly. An invalid address will likely crash q.

# More
* [whitepaper.md](whitepaper.md) explains the k0 struct and how kdb+ uses memory
* [demo.q](demo.q) has step-by-step demos: run `q demo.q`, then ``go`atoms`` and `n[]` for each line. Run the `crash` demo last, as it kills the process.
