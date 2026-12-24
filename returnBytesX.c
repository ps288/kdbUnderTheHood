#define KXVER 3
#include"k.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>



static K copyBytes(void *p, size_t len)
{
    K x=ktn(KG,len);
    memcpy(kG(x),p,len);
    return x;
}


//takes any K object as argument
//returns a a list of bytes (as a K object)
K objBytes(K x)
{
        switch(xt) {

                case   0: return copyBytes(x,16+8*xn); break;
                case  -1: return copyBytes(x,9); break;
                case  -2: return copyBytes(x,32); break;
                case  -4: return copyBytes(x,9); break;
                case  -5: return copyBytes(x,10); break;
                case  -6: return copyBytes(x,12); break;
                case  -7: return copyBytes(x,16); break;
                case  -8: return copyBytes(x,12); break;
                case  -9: return copyBytes(x,16); break;
                case -10: return copyBytes(x,9); break;
                case -11: return copyBytes(x,16); break;
                case -12: return copyBytes(x,16); break;
                case -13: return copyBytes(x,12); break;
                case -14: return copyBytes(x,12); break;
                case -15: return copyBytes(x,16); break;
                case -16: return copyBytes(x,16); break;
                case -17: return copyBytes(x,12); break;
                case -18: return copyBytes(x,12); break;
                case -19: return copyBytes(x,12); break;

                case -76 ... -20: return copyBytes(x,24); break;  //enumerated symbol atoms: 8 byte index then 8 byte pointer to the domain name

                case   1: return copyBytes(x,16+xn); break;
                case   2: return copyBytes(x,16+16*xn); break;
                case   4: return copyBytes(x,16+xn); break;
                case   5: return copyBytes(x,16+2*xn); break;
                case   6: return copyBytes(x,16+4*xn); break;
                case   7: return copyBytes(x,16+8*xn); break;
                case   8: return copyBytes(x,16+4*xn); break;
                case   9: return copyBytes(x,16+8*xn); break;
                case   10: return copyBytes(x,16+xn); break;
                case   11: return copyBytes(x,16+8*xn); break;
                case   12: return copyBytes(x,16+8*xn); break;
                case   13: return copyBytes(x,16+4*xn); break;
                case   14: return copyBytes(x,16+4*xn); break;
                case   15: return copyBytes(x,16+8*xn); break;
                case   16: return copyBytes(x,16+8*xn); break;
                case   17: return copyBytes(x,16+4*xn); break;
                case   18: return copyBytes(x,16+4*xn); break;
                case   19: return copyBytes(x,16+4*xn); break;

                //enumerated symbol lists: 8 byte indices then, if in memory, an 8 byte pointer to the domain name
                //m is negative when mapped from disk. The pointer is then before the struct, so don't read past the end
                case   20 ... 76: return copyBytes(x,16+8*xn+(x->m<0?0:8)); break;

                case   77: return copyBytes(x,16+8*xn); break;

                case   98: return copyBytes(x,16); break;
                case   99: return copyBytes(x,32); break;
                case   100: return copyBytes(x,16+8*xn); break;
                case   101: return copyBytes(x,16); break;
                case   102: return copyBytes(x,16); break;
                case   103: return copyBytes(x,16); break;
                case   104: return copyBytes(x,16+8*xn); break;
                case   105: return copyBytes(x,32); break;
                case   106 ... 111: return copyBytes(x,16); break;
                case   112: return copyBytes(x,16+8*xn); break;

                default: return krr("notimplemented"); break;
                //default: return copyBytes(x,32); break;
        }
        return (K) 0;
}

K rawCount(K x)
{
        return kj(xn);
}

K getAddress(K x)
{
        K r=ktn(KG,8);
        memcpy(kG(r),&x,8);
        return r;
}

K objBytesAt(K x)
{
        if(4!=xt) return krr("type");
        if(8!=xn) return krr("length");
        return objBytes(*(K*) kG(x));
}

K typeAt(K x)
{
        if(4!=xt) return krr("type");
        if(8!=xn) return krr("length");
        return kh((*kK(x))->t);
}

K rawCountAt(K x)
{
        if(4!=xt) return krr("type");
        if(8!=xn) return krr("length");
        return kj((*kK(x))->n);
}

//directly get the symbol at given memory location
K symAt(K x)
{
        if(4!=xt) return krr("type");
        if(8!=xn) return krr("length");
        return ks(*(S*) kG(x));
}

//returns the bytes at given location until null terminator is hit
K cstringAt(K x)
{
        if(4!=xt) return krr("type");
        if(8!=xn) return krr("length");

        char* p = (char*) *(K*) kG(x);
        int len = strlen(p);

        return copyBytes(*(K*) kG(x), len);
}

//returns y (y->j) bytes starting at memory location x
K bytesAt(K x, K y)
{
        if(4!=xt) return krr("type");
        if(8!=xn) return krr("length");

        if(-7!=y->t) return krr("type");

        return copyBytes(*(K*) kG(x), y->j);
}





//objBytes:`returnBytesX 2:(`objBytes;1)
//objBytesAt:`returnBytesX 2:(`objBytesAt;1)
//symAt:`returnBytesX 2:(`symAt;1);
//cstringAt:`returnBytesX 2:(`cstringAt;1);
//bytesAt:`returnBytesX 2:(`bytesAt;2);
