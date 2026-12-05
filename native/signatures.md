# Game code the native library depends on

Written by `native\signatures.py` from the installed game. Do not edit it: run the script again.

| | |
|---|---|
| Game build | 3.0.88.46235 |
| `Cyberpunk2077.exe` | linked on 2026-10-19 (time stamp `6AD55DAF`), 66704848 bytes |
| Address list | linker map of `6ad55daf (Mon Oct 19 02:00:47 2026)` |

The library finds this code by RED4ext address hashes, which RED4ext resolves through the address list that ships with the game (`bin\x64\cyberpunk2077_addresses.json`). This document records what the hashes lead to in the build above: after a game update, the code of a function can be compared with what is here, and a function whose hash is gone can be found again by its signature.

- **RVA** is the offset from the address the executable is loaded at. `0001:0097c1fc` in the address list is that many bytes into the first section: RVA `0x1000 + 0x97c1fc`.
- **Signature** is the code's bytes with `??` in place of what a new build is likely to change: 32-bit displacements (addresses relative to the instruction, offsets of fields and of stack variables), the targets of near calls and jumps, and 64-bit addresses. One-byte displacements, short jumps and constants are kept. A signature is the shortest run of whole instructions which is in the code of this build exactly once and has at least 16 fixed bytes.
- In the listings, the comment of a call or a jump out of the function tells what is at its target, and the comment of an operand relative to the instruction tells its section and RVA: `hash N` is a hash of the address list, a `k...Hash` name is one of the library's own constants.
- After a game update, `python native\signatures.py --check <this file>` looks every signature up in the installed game and tells whether each hash still leads to the same code.

| Constant | Hash | RVA | Size | Signature |
|---|---|---|---|---|
| [kIsProxyThereHash](#kisproxytherehash) | 3901166127 | `0x612F90` | 117 bytes | 18 bytes |
| [kGetProxyHash](#kgetproxyhash) | 1570510966 | `0x6174F0` | 50 bytes | 36 bytes |
| [kTakeProxyHash](#ktakeproxyhash) | 4224462602 | `0x27D430` | 303 bytes | 24 bytes |
| [kGiveProxyHash](#kgiveproxyhash) | 919150295 | `0x27D374` | 85 bytes | 18 bytes |
| [kOpenProxyHash](#kopenproxyhash) | 1210388152 | `0x612ED4` | 93 bytes | 22 bytes |
| [kCloseProxyHash](#kcloseproxyhash) | 200045 | `0x612EAC` | 39 bytes | 18 bytes |
| [kSetProxyStateHash](#ksetproxystatehash) | 1403400784 | `0x613258` | 198 bytes | 18 bytes |
| [kSetPlacedTransformHash](#ksetplacedtransformhash) | 1828854026 | `0x61DDC8` | 198 bytes | 24 bytes |
| [kEnableVehiclePhysicsHash](#kenablevehiclephysicshash) | 2793083181 | `0x2B94C98` | 83 bytes | 27 bytes |
| [kLeaveTrafficHash](#kleavetraffichash) | 2725384453 | `0x15B5E24` | 100 bytes | 40 bytes |
| [kToggleVehiclePhysicsHash](#ktogglevehiclephysicshash) | 2592348558 | `0x6E4E80` | 475 bytes | 32 bytes |
| [kRotateCameraHash](#krotatecamerahash) | 2531201123 | `0x39CA70` | 532 bytes | 30 bytes |
| [kUpdateLookHash](#kupdatelookhash) | 4250476093 | `0x51CFA8` | 1399 bytes | 42 bytes |
| [kSetWeatherHash](#ksetweatherhash) | 2334794340 | `0x97D1FC` | 329 bytes | 33 bytes |
| [kWeatherTickHash](#kweathertickhash) | 3840414342 | `0x51F2B0` | 416 bytes | 22 bytes |
| [kKeepTimeHash](#kkeeptimehash) | 989664331 | `0x51F1C8` | 232 bytes | 17 bytes |
| [kTimeUpdateHash](#ktimeupdatehash) | 4103279179 | `0x7C0CA0` | 1102 bytes | 28 bytes |
| [kFillEnvironmentHash](#kfillenvironmenthash) | 4266402138 | `0x491328` | 146 bytes | 24 bytes |
| [kEnvironmentVtableHash](#kenvironmentvtablehash) | 705695411 | `0x308F868` | table | 25 bytes, in the function at 0x8BA15C |
| [kWeatherVtableHash](#kweathervtablehash) | 112137041 | `0x308F580` | table | 27 bytes, in the function at 0x8B8810 |
| [kTimeSystemVtableHash](#ktimesystemvtablehash) | 1763051579 | `0x30BD228` | table | 20 bytes, in the function at 0xB268F4 |

## Functions

### kIsProxyThereHash

`bool (manager, id)`: tells whether the physics proxy manager has a proxy with this id.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:42` |
| Hash | 3901166127 |
| Secondary hash | `dfbf81dd19ea78920c1375a7238dd899c84a0cc510252512c5d0617683af9d2a` |
| Address list | `0001:00611f90` |
| RVA | `0x612F90` (`0x140612F90` at the preferred base) |
| Size | 117 bytes, 34 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 08 57 48 83 EC 20 8B DA 48 8B F9 83 FA FF
```

```asm
00612F90  48 89 5C 24 08                   mov     qword ptr [rsp + 8], rbx
00612F95  57                               push    rdi
00612F96  48 83 EC 20                      sub     rsp, 0x20
00612F9A  8B DA                            mov     ebx, edx
00612F9C  48 8B F9                         mov     rdi, rcx
00612F9F  83 FA FF                         cmp     edx, -1
00612FA2  74 54                            je      0x612ff8
00612FA4  B8 FF FF 00 00                   mov     eax, 0xffff
00612FA9  66 3B D8                         cmp     bx, ax
00612FAC  73 4A                            jae     0x612ff8
00612FAE  0F B7 D3                         movzx   edx, bx
00612FB1  8B C3                            mov     eax, ebx
00612FB3  C1 E8 10                         shr     eax, 0x10
00612FB6  66 3B 84 51 10 20 10 00          cmp     ax, word ptr [rcx + rdx*2 + 0x102010]
00612FBE  75 38                            jne     0x612ff8
00612FC0  48 8D 91 54 20 2E 00             lea     rdx, [rcx + 0x2e2054]
00612FC7  48 8D 4C 24 40                   lea     rcx, [rsp + 0x40]
00612FCC  E8 CF 7D 9E 01                   call    0x1ffada0                                 ; hash 124131890, 1248140025
00612FD1  0F B7 D3                         movzx   edx, bx
00612FD4  8B C2                            mov     eax, edx
00612FD6  83 E2 1F                         and     edx, 0x1f
00612FD9  48 C1 E8 05                      shr     rax, 5
00612FDD  8B 8C 87 68 20 2E 00             mov     ecx, dword ptr [rdi + rax*4 + 0x2e2068]
00612FE4  0F A3 D1                         bt      ecx, edx
00612FE7  48 8B 4C 24 40                   mov     rcx, qword ptr [rsp + 0x40]
00612FEC  0F 93 C0                         setae   al
00612FEF  83 CA FF                         or      edx, 0xffffffff
00612FF2  F0 0F C0 11                      lock xadd byte ptr [rcx], dl
00612FF6  EB 02                            jmp     0x612ffa
00612FF8  32 C0                            xor     al, al
00612FFA  48 8B 5C 24 30                   mov     rbx, qword ptr [rsp + 0x30]
00612FFF  48 83 C4 20                      add     rsp, 0x20
00613003  5F                               pop     rdi
00613004  C3                               ret
```

### kGetProxyHash

`void* (id)`: returns the physics proxy with this id. Never called: the library reads the location of the proxy manager pointer out of its code.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:43` |
| Hash | 1570510966 |
| Secondary hash | `d2466fa006ec3488c4e4d0f47857f2efa25481de79727d85f9c8619a79ef6446` |
| Address list | `0001:006164f0` |
| RVA | `0x6174F0` (`0x1406174F0` at the preferred base) |
| Size | 50 bytes, 13 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 83 EC 30 44 8B C1 48 8D 54 24 20 48 8B 0D ?? ?? ?? ?? E8 ?? ?? ?? ?? 48 8B 5C 24 20 48 8D 4C 24 20
```

```asm
006174F0  40 53                            push    rbx
006174F2  48 83 EC 30                      sub     rsp, 0x30
006174F6  44 8B C1                         mov     r8d, ecx
006174F9  48 8D 54 24 20                   lea     rdx, [rsp + 0x20]
006174FE  48 8B 0D CB 58 5E 03             mov     rcx, qword ptr [rip + 0x35e58cb]          ; .data 0x3bfcdd0, hash 37956006
00617505  E8 26 5F C6 FF                   call    0x27d430                                  ; kTakeProxyHash
0061750A  48 8B 5C 24 20                   mov     rbx, qword ptr [rsp + 0x20]
0061750F  48 8D 4C 24 20                   lea     rcx, [rsp + 0x20]
00617514  E8 5B 5E C6 FF                   call    0x27d374                                  ; kGiveProxyHash
00617519  48 8B C3                         mov     rax, rbx
0061751C  48 83 C4 30                      add     rsp, 0x30
00617520  5B                               pop     rbx
00617521  C3                               ret
```

### kTakeProxyHash

`(manager, out, id)`: acquires a reference to a physics proxy.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:44` |
| Hash | 4224462602 |
| Secondary hash | `df71f3a16e057fc4610164575f02e085c08eb486efd49101c3a7fcfdd54f6013` |
| Address list | `0001:0027c430` |
| RVA | `0x27D430` (`0x14027D430` at the preferred base) |
| Size | 303 bytes, 90 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 08 48 89 74 24 20 55 57 41 56 48 8B EC 48 83 EC 50 41 8B D8
```

```asm
0027D430  48 89 5C 24 08                   mov     qword ptr [rsp + 8], rbx
0027D435  48 89 74 24 20                   mov     qword ptr [rsp + 0x20], rsi
0027D43A  55                               push    rbp
0027D43B  57                               push    rdi
0027D43C  41 56                            push    r14
0027D43E  48 8B EC                         mov     rbp, rsp
0027D441  48 83 EC 50                      sub     rsp, 0x50
0027D445  41 8B D8                         mov     ebx, r8d
0027D448  4C 8B F2                         mov     r14, rdx
0027D44B  48 8B F1                         mov     rsi, rcx
0027D44E  41 83 F8 FF                      cmp     r8d, -1
0027D452  74 7F                            je      0x27d4d3
0027D454  B8 FF FF 00 00                   mov     eax, 0xffff
0027D459  66 3B D8                         cmp     bx, ax
0027D45C  73 75                            jae     0x27d4d3
0027D45E  0F B7 FB                         movzx   edi, bx
0027D461  8B C3                            mov     eax, ebx
0027D463  C1 E8 10                         shr     eax, 0x10
0027D466  66 3B 84 79 10 20 10 00          cmp     ax, word ptr [rcx + rdi*2 + 0x102010]
0027D46E  75 63                            jne     0x27d4d3
0027D470  48 8D 91 54 20 2E 00             lea     rdx, [rcx + 0x2e2054]
0027D477  48 8D 4D 28                      lea     rcx, [rbp + 0x28]
0027D47B  E8 20 D9 D7 01                   call    0x1ffada0                                 ; hash 124131890, 1248140025
0027D480  44 0F B7 C3                      movzx   r8d, bx
0027D484  41 8B C0                         mov     eax, r8d
0027D487  48 C1 E8 05                      shr     rax, 5
0027D48B  83 C9 FF                         or      ecx, 0xffffffff
0027D48E  8B 94 86 68 20 2E 00             mov     edx, dword ptr [rsi + rax*4 + 0x2e2068]
0027D495  48 8B 45 28                      mov     rax, qword ptr [rbp + 0x28]
0027D499  F0 0F C0 08                      lock xadd byte ptr [rax], cl
0027D49D  41 83 E0 1F                      and     r8d, 0x1f
0027D4A1  44 0F A3 C2                      bt      edx, r8d
0027D4A5  72 2C                            jb      0x27d4d3
0027D4A7  48 03 FF                         add     rdi, rdi
0027D4AA  48 8B 84 FE 20 20 00 00          mov     rax, qword ptr [rsi + rdi*8 + 0x2020]
0027D4B2  48 8B 8C FE 18 20 00 00          mov     rcx, qword ptr [rsi + rdi*8 + 0x2018]
0027D4BA  48 89 4D D0                      mov     qword ptr [rbp - 0x30], rcx
0027D4BE  48 89 45 D8                      mov     qword ptr [rbp - 0x28], rax
0027D4C2  48 85 C0                         test    rax, rax
0027D4C5  74 03                            je      0x27d4ca
0027D4C7  F0 FF 00                         lock inc dword ptr [rax]
0027D4CA  BB 01 00 00 00                   mov     ebx, 1
0027D4CF  33 D2                            xor     edx, edx
0027D4D1  EB 11                            jmp     0x27d4e4
0027D4D3  33 C9                            xor     ecx, ecx
0027D4D5  0F 57 C0                         xorps   xmm0, xmm0
0027D4D8  33 C0                            xor     eax, eax
0027D4DA  F3 0F 7F 45 F0                   movdqu  xmmword ptr [rbp - 0x10], xmm0
0027D4DF  33 DB                            xor     ebx, ebx
0027D4E1  8D 51 02                         lea     edx, [rcx + 2]
0027D4E4  49 89 0E                         mov     qword ptr [r14], rcx
0027D4E7  49 89 46 08                      mov     qword ptr [r14 + 8], rax
0027D4EB  48 85 C0                         test    rax, rax
0027D4EE  74 03                            je      0x27d4f3
0027D4F0  F0 FF 00                         lock inc dword ptr [rax]
0027D4F3  85 D2                            test    edx, edx
0027D4F5  74 09                            je      0x27d500
0027D4F7  48 8D 4D F0                      lea     rcx, [rbp - 0x10]
0027D4FB  E8 74 FE FF FF                   call    0x27d374                                  ; kGiveProxyHash
0027D500  85 DB                            test    ebx, ebx
0027D502  74 43                            je      0x27d547
0027D504  48 8B 4D D8                      mov     rcx, qword ptr [rbp - 0x28]
0027D508  48 85 C9                         test    rcx, rcx
0027D50B  74 3A                            je      0x27d547
0027D50D  83 C8 FF                         or      eax, 0xffffffff
0027D510  F0 0F C1 01                      lock xadd dword ptr [rcx], eax
0027D514  83 F8 01                         cmp     eax, 1
0027D517  75 2E                            jne     0x27d547
0027D519  48 8D 4D D0                      lea     rcx, [rbp - 0x30]
0027D51D  E8 8E 7B FF FF                   call    0x2750b0                                  ; hash 859509764
0027D522  48 8B 5D D0                      mov     rbx, qword ptr [rbp - 0x30]
0027D526  48 85 DB                         test    rbx, rbx
0027D529  74 1C                            je      0x27d547
0027D52B  48 8B 03                         mov     rax, qword ptr [rbx]
0027D52E  33 D2                            xor     edx, edx
0027D530  48 8B CB                         mov     rcx, rbx
0027D533  FF 10                            call    qword ptr [rax]
0027D535  48 83 65 E8 00                   and     qword ptr [rbp - 0x18], 0
0027D53A  48 8D 4D E0                      lea     rcx, [rbp - 0x20]
0027D53E  48 89 5D E0                      mov     qword ptr [rbp - 0x20], rbx
0027D542  E8 4D F7 A3 00                   call    0xcbcc94                                  ; hash 1535188732
0027D547  4C 8D 5C 24 50                   lea     r11, [rsp + 0x50]
0027D54C  49 8B C6                         mov     rax, r14
0027D54F  49 8B 5B 20                      mov     rbx, qword ptr [r11 + 0x20]
0027D553  49 8B 73 38                      mov     rsi, qword ptr [r11 + 0x38]
0027D557  49 8B E3                         mov     rsp, r11
0027D55A  41 5E                            pop     r14
0027D55C  5F                               pop     rdi
0027D55D  5D                               pop     rbp
0027D55E  C3                               ret
```

### kGiveProxyHash

`(taken)`: releases a reference acquired by kTakeProxyHash.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:45` |
| Hash | 919150295 |
| Secondary hash | `ff8ffcc3eee768821541c584786546608f6f83bc7d110ce7848856b5b4e89a9e` |
| Address list | `0001:0027c374` |
| RVA | `0x27D374` (`0x14027D374` at the preferred base) |
| Size | 85 bytes, 27 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 83 EC 30 48 8B D9 48 8B 49 08 48 85 C9 74 0C
```

```asm
0027D374  40 53                            push    rbx
0027D376  48 83 EC 30                      sub     rsp, 0x30
0027D37A  48 8B D9                         mov     rbx, rcx
0027D37D  48 8B 49 08                      mov     rcx, qword ptr [rcx + 8]
0027D381  48 85 C9                         test    rcx, rcx
0027D384  74 0C                            je      0x27d392
0027D386  83 C8 FF                         or      eax, 0xffffffff
0027D389  F0 0F C1 01                      lock xadd dword ptr [rcx], eax
0027D38D  83 F8 01                         cmp     eax, 1
0027D390  74 06                            je      0x27d398
0027D392  48 83 C4 30                      add     rsp, 0x30
0027D396  5B                               pop     rbx
0027D397  C3                               ret
0027D398  48 8B CB                         mov     rcx, rbx
0027D39B  E8 10 7D FF FF                   call    0x2750b0                                  ; hash 859509764
0027D3A0  48 8B 1B                         mov     rbx, qword ptr [rbx]
0027D3A3  48 85 DB                         test    rbx, rbx
0027D3A6  74 EA                            je      0x27d392
0027D3A8  48 8B 03                         mov     rax, qword ptr [rbx]
0027D3AB  33 D2                            xor     edx, edx
0027D3AD  48 8B CB                         mov     rcx, rbx
0027D3B0  FF 10                            call    qword ptr [rax]
0027D3B2  48 83 64 24 28 00                and     qword ptr [rsp + 0x28], 0
0027D3B8  48 8D 4C 24 20                   lea     rcx, [rsp + 0x20]
0027D3BD  48 89 5C 24 20                   mov     qword ptr [rsp + 0x20], rbx
0027D3C2  E8 CD F8 A3 00                   call    0xcbcc94                                  ; hash 1535188732
0027D3C7  EB C9                            jmp     0x27d392
```

### kOpenProxyHash

`(out, id)`: called before a body is changed; determines whether the change is applied at once or queued until the physics step is over.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:46` |
| Hash | 1210388152 |
| Secondary hash | `03a0205d973e9956250a7e13506d8eff5deeea7b07bb81f17b8db4f4aad3c577` |
| Address list | `0001:00611ed4` |
| RVA | `0x612ED4` (`0x140612ED4` at the preferred base) |
| Size | 93 bytes, 27 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 08 57 48 83 EC 20 48 83 21 00 48 8B F9 48 83 61 08 00
```

```asm
00612ED4  48 89 5C 24 08                   mov     qword ptr [rsp + 8], rbx
00612ED9  57                               push    rdi
00612EDA  48 83 EC 20                      sub     rsp, 0x20
00612EDE  48 83 21 00                      and     qword ptr [rcx], 0
00612EE2  48 8B F9                         mov     rdi, rcx
00612EE5  48 83 61 08 00                   and     qword ptr [rcx + 8], 0
00612EEA  8B DA                            mov     ebx, edx
00612EEC  89 51 10                         mov     dword ptr [rcx + 0x10], edx
00612EEF  48 8B 0D DA 9E 5E 03             mov     rcx, qword ptr [rip + 0x35e9eda]          ; .data 0x3bfcdd0, hash 37956006
00612EF6  E8 95 00 00 00                   call    0x612f90                                  ; kIsProxyThereHash
00612EFB  84 C0                            test    al, al
00612EFD  74 24                            je      0x612f23
00612EFF  48 8B 0D CA 9E 5E 03             mov     rcx, qword ptr [rip + 0x35e9eca]          ; .data 0x3bfcdd0, hash 37956006
00612F06  8B D3                            mov     edx, ebx
00612F08  E8 BF A4 C6 FF                   call    0x27d3cc                                  ; hash 3183549718
00612F0D  48 89 07                         mov     qword ptr [rdi], rax
00612F10  48 85 C0                         test    rax, rax
00612F13  74 0E                            je      0x612f23
00612F15  8B D3                            mov     edx, ebx
00612F17  48 8B C8                         mov     rcx, rax
00612F1A  E8 E9 00 00 00                   call    0x613008                                  ; hash 4173407735
00612F1F  48 89 47 08                      mov     qword ptr [rdi + 8], rax
00612F23  48 8B 5C 24 30                   mov     rbx, qword ptr [rsp + 0x30]
00612F28  48 8B C7                         mov     rax, rdi
00612F2B  48 83 C4 20                      add     rsp, 0x20
00612F2F  5F                               pop     rdi
00612F30  C3                               ret
```

### kCloseProxyHash

`(opened)`: called after a body is changed.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:47` |
| Hash | 200045 |
| Secondary hash | `8f35a4312eca790b70ca396faeb34756f8fdbf87ef869fa4be9f2d8ddb33e3fa` |
| Address list | `0001:00611eac` |
| RVA | `0x612EAC` (`0x140612EAC` at the preferred base) |
| Size | 39 bytes, 13 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 83 EC 20 48 8B 41 08 48 8B D9 48 85 C0 74 0F
```

```asm
00612EAC  40 53                            push    rbx
00612EAE  48 83 EC 20                      sub     rsp, 0x20
00612EB2  48 8B 41 08                      mov     rax, qword ptr [rcx + 8]
00612EB6  48 8B D9                         mov     rbx, rcx
00612EB9  48 85 C0                         test    rax, rax
00612EBC  74 0F                            je      0x612ecd
00612EBE  8B 08                            mov     ecx, dword ptr [rax]
00612EC0  48 8B D0                         mov     rdx, rax
00612EC3  E8 6C 00 00 00                   call    0x612f34                                  ; hash 1157372833
00612EC8  48 83 63 08 00                   and     qword ptr [rbx + 8], 0
00612ECD  48 83 C4 20                      add     rsp, 0x20
00612ED1  5B                               pop     rbx
00612ED2  C3                               ret
```

### kSetProxyStateHash

`(id, queue, block, body, shape, what, value, value size, flags)`: changes the state of a physics body.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:48` |
| Hash | 1403400784 |
| Secondary hash | `1c7f78cca4af237c39bdfbffafffda528a3a972c91d2498a4e82334e3fa1f6c0` |
| Address list | `0001:00612258` |
| RVA | `0x613258` (`0x140613258` at the preferred base) |
| Size | 198 bytes, 45 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 83 EC 50 41 8B D9 4D 8B D8 4C 8B D2 48 85 D2
```

```asm
00613258  40 53                            push    rbx
0061325A  48 83 EC 50                      sub     rsp, 0x50
0061325E  41 8B D9                         mov     ebx, r9d
00613261  4D 8B D8                         mov     r11, r8
00613264  4C 8B D2                         mov     r10, rdx
00613267  48 85 D2                         test    rdx, rdx
0061326A  74 4A                            je      0x6132b6
0061326C  8A 84 24 A0 00 00 00             mov     al, byte ptr [rsp + 0xa0]
00613273  44 8B C3                         mov     r8d, ebx
00613276  44 8B 8C 24 80 00 00 00          mov     r9d, dword ptr [rsp + 0x80]
0061327E  49 8B D3                         mov     rdx, r11
00613281  88 44 24 38                      mov     byte ptr [rsp + 0x38], al
00613285  49 8B CA                         mov     rcx, r10
00613288  8B 84 24 98 00 00 00             mov     eax, dword ptr [rsp + 0x98]
0061328F  89 44 24 30                      mov     dword ptr [rsp + 0x30], eax
00613293  48 8B 84 24 90 00 00 00          mov     rax, qword ptr [rsp + 0x90]
0061329B  48 89 44 24 28                   mov     qword ptr [rsp + 0x28], rax
006132A0  8B 84 24 88 00 00 00             mov     eax, dword ptr [rsp + 0x88]
006132A7  89 44 24 20                      mov     dword ptr [rsp + 0x20], eax
006132AB  E8 70 00 00 00                   call    0x613320                                  ; hash 356723770
006132B0  48 83 C4 50                      add     rsp, 0x50
006132B4  5B                               pop     rbx
006132B5  C3                               ret
006132B6  44 8B C1                         mov     r8d, ecx
006132B9  48 8D 54 24 40                   lea     rdx, [rsp + 0x40]
006132BE  48 8B 0D 0B 9B 5E 03             mov     rcx, qword ptr [rip + 0x35e9b0b]          ; .data 0x3bfcdd0, hash 37956006
006132C5  E8 66 A1 C6 FF                   call    0x27d430                                  ; kTakeProxyHash
006132CA  48 8B 4C 24 40                   mov     rcx, qword ptr [rsp + 0x40]
006132CF  48 85 C9                         test    rcx, rcx
006132D2  75 0C                            jne     0x6132e0
006132D4  48 8D 4C 24 40                   lea     rcx, [rsp + 0x40]
006132D9  E8 96 A0 C6 FF                   call    0x27d374                                  ; kGiveProxyHash
006132DE  EB D0                            jmp     0x6132b0
006132E0  8A 84 24 A0 00 00 00             mov     al, byte ptr [rsp + 0xa0]
006132E7  8B D3                            mov     edx, ebx
006132E9  4C 8B 11                         mov     r10, qword ptr [rcx]
006132EC  44 8B 8C 24 88 00 00 00          mov     r9d, dword ptr [rsp + 0x88]
006132F4  44 8B 84 24 80 00 00 00          mov     r8d, dword ptr [rsp + 0x80]
006132FC  88 44 24 30                      mov     byte ptr [rsp + 0x30], al
00613300  8B 84 24 98 00 00 00             mov     eax, dword ptr [rsp + 0x98]
00613307  89 44 24 28                      mov     dword ptr [rsp + 0x28], eax
0061330B  48 8B 84 24 90 00 00 00          mov     rax, qword ptr [rsp + 0x90]
00613313  48 89 44 24 20                   mov     qword ptr [rsp + 0x20], rax
00613318  41 FF 52 58                      call    qword ptr [r10 + 0x58]
0061331C  EB B6                            jmp     0x6132d4
```

### kSetPlacedTransformHash

`void (ent::IPlacedComponent*, const WorldTransform&)`: sets the world transform of a placed component.

| | |
|---|---|
| Source | `native\src\Placement.cpp:22` |
| Hash | 1828854026 |
| Secondary hash | `f6799427bc261c8dbe0cf7890fcc7c898054b04ead1ee206f79075f4fd92f552` |
| Address list | `0001:0061cdc8` |
| RVA | `0x61DDC8` (`0x14061DDC8` at the preferred base) |
| Size | 198 bytes, 45 instructions |

Signature, at the function's start + 0x0:

```
48 83 EC 38 F3 0F 10 0D ?? ?? ?? ?? 4C 8B C1 8B 81 ?? ?? ?? ?? 4C 8B CA
```

```asm
0061DDC8  48 83 EC 38                      sub     rsp, 0x38
0061DDCC  F3 0F 10 0D 08 BA 19 03          movss   xmm1, dword ptr [rip + 0x319ba08]         ; .rdata 0x37b97dc, hash 654574637
0061DDD4  4C 8B C1                         mov     r8, rcx
0061DDD7  8B 81 C0 00 00 00                mov     eax, dword ptr [rcx + 0xc0]
0061DDDD  4C 8B CA                         mov     r9, rdx
0061DDE0  2B 02                            sub     eax, dword ptr [rdx]
0061DDE2  66 0F 6E C0                      movd    xmm0, eax
0061DDE6  8B 81 C4 00 00 00                mov     eax, dword ptr [rcx + 0xc4]
0061DDEC  2B 42 04                         sub     eax, dword ptr [rdx + 4]
0061DDEF  0F 5B C0                         cvtdq2ps xmm0, xmm0
0061DDF2  F3 0F 59 C1                      mulss   xmm0, xmm1
0061DDF6  F3 0F 11 44 24 20                movss   dword ptr [rsp + 0x20], xmm0
0061DDFC  66 0F 6E C0                      movd    xmm0, eax
0061DE00  8B 81 C8 00 00 00                mov     eax, dword ptr [rcx + 0xc8]
0061DE06  48 8D 4C 24 20                   lea     rcx, [rsp + 0x20]
0061DE0B  2B 42 08                         sub     eax, dword ptr [rdx + 8]
0061DE0E  0F 5B C0                         cvtdq2ps xmm0, xmm0
0061DE11  F3 0F 59 C1                      mulss   xmm0, xmm1
0061DE15  F3 0F 11 44 24 24                movss   dword ptr [rsp + 0x24], xmm0
0061DE1B  66 0F 6E C0                      movd    xmm0, eax
0061DE1F  0F 5B C0                         cvtdq2ps xmm0, xmm0
0061DE22  F3 0F 59 C1                      mulss   xmm0, xmm1
0061DE26  F3 0F 10 0D 92 B9 19 03          movss   xmm1, dword ptr [rip + 0x319b992]         ; .rdata 0x37b97c0, hash 670893225
0061DE2E  F3 0F 11 44 24 28                movss   dword ptr [rsp + 0x28], xmm0
0061DE34  E8 77 18 C5 FF                   call    0x26f6b0                                  ; hash 42732809
0061DE39  84 C0                            test    al, al
0061DE3B  74 19                            je      0x61de56
0061DE3D  48 83 C2 10                      add     rdx, 0x10
0061DE41  49 8D 88 D0 00 00 00             lea     rcx, [r8 + 0xd0]
0061DE48  E8 1F 71 DE FF                   call    0x404f6c                                  ; hash 3652455269
0061DE4D  84 C0                            test    al, al
0061DE4F  74 05                            je      0x61de56
0061DE51  48 83 C4 38                      add     rsp, 0x38
0061DE55  C3                               ret
0061DE56  F2 41 0F 10 01                   movsd   xmm0, qword ptr [r9]
0061DE5B  F2 41 0F 11 80 C0 00 00 00       movsd   qword ptr [r8 + 0xc0], xmm0
0061DE64  41 8B 41 08                      mov     eax, dword ptr [r9 + 8]
0061DE68  41 89 80 C8 00 00 00             mov     dword ptr [r8 + 0xc8], eax
0061DE6F  41 0F 10 41 10                   movups  xmm0, xmmword ptr [r9 + 0x10]
0061DE74  41 0F 11 80 D0 00 00 00          movups  xmmword ptr [r8 + 0xd0], xmm0
0061DE7C  49 8B 48 50                      mov     rcx, qword ptr [r8 + 0x50]
0061DE80  48 85 C9                         test    rcx, rcx
0061DE83  74 CC                            je      0x61de51
0061DE85  48 83 C4 38                      add     rsp, 0x38
0061DE89  E9 0E 77 DE FF                   jmp     0x40559c                                  ; hash 2122649714
```

### kEnableVehiclePhysicsHash

`vehicle::BaseObject::ForceEnablePhysics`: makes the physics simulate a vehicle again, whatever was suppressing it.

| | |
|---|---|
| Source | `native\src\Vehicles.cpp:19` |
| Hash | 2793083181 |
| Secondary hash | `ecb2ede159a893508373bf9b8a90ac570352eacaa1848840f9ccdcac84271d4c` |
| Address list | `0001:02b93c98` |
| RVA | `0x2B94C98` (`0x142B94C98` at the preferred base) |
| Size | 83 bytes, 24 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 08 57 48 83 EC 20 48 8B 81 ?? ?? ?? ?? 33 DB 48 8B F9 48 85 C0 74 0A
```

```asm
02B94C98  48 89 5C 24 08                   mov     qword ptr [rsp + 8], rbx
02B94C9D  57                               push    rdi
02B94C9E  48 83 EC 20                      sub     rsp, 0x20
02B94CA2  48 8B 81 D0 02 00 00             mov     rax, qword ptr [rcx + 0x2d0]
02B94CA9  33 DB                            xor     ebx, ebx
02B94CAB  48 8B F9                         mov     rdi, rcx
02B94CAE  48 85 C0                         test    rax, rax
02B94CB1  74 0A                            je      0x2b94cbd
02B94CB3  C7 80 A0 00 00 00 00 00 80 3F    mov     dword ptr [rax + 0xa0], 0x3f800000
02B94CBD  8B CB                            mov     ecx, ebx
02B94CBF  BA 01 00 00 00                   mov     edx, 1
02B94CC4  D3 E2                            shl     edx, cl
02B94CC6  85 97 60 02 00 00                test    dword ptr [rdi + 0x260], edx
02B94CCC  74 0B                            je      0x2b94cd9
02B94CCE  41 B0 01                         mov     r8b, 1
02B94CD1  48 8B CF                         mov     rcx, rdi
02B94CD4  E8 A7 01 B5 FD                   call    0x6e4e80                                  ; kToggleVehiclePhysicsHash
02B94CD9  FF C3                            inc     ebx
02B94CDB  83 FB 20                         cmp     ebx, 0x20
02B94CDE  72 DD                            jb      0x2b94cbd
02B94CE0  48 8B 5C 24 30                   mov     rbx, qword ptr [rsp + 0x30]
02B94CE5  48 83 C4 20                      add     rsp, 0x20
02B94CE9  5F                               pop     rdi
02B94CEA  C3                               ret
```

### kLeaveTrafficHash

`bool (vehicle::BaseObject*)`: detaches a vehicle from traffic and hands it over to the physics.

| | |
|---|---|
| Source | `native\src\Vehicles.cpp:26` |
| Hash | 2725384453 |
| Secondary hash | `e76dce5b08b2d6cd651d44010cf0d3d40532ea74cd755c89e9d225f0236ec448` |
| Address list | `0001:015b4e24` |
| RVA | `0x15B5E24` (`0x1415B5E24` at the preferred base) |
| Size | 100 bytes, 28 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 83 EC 20 48 8B 81 ?? ?? ?? ?? 48 8B D9 48 8B 15 ?? ?? ?? ?? 48 8B 08 48 8B 01 FF 50 08 48 8B C8 48 8B 10 FF 92
```

```asm
015B5E24  40 53                            push    rbx
015B5E26  48 83 EC 20                      sub     rsp, 0x20
015B5E2A  48 8B 81 C0 00 00 00             mov     rax, qword ptr [rcx + 0xc0]
015B5E31  48 8B D9                         mov     rbx, rcx
015B5E34  48 8B 15 15 EB 60 02             mov     rdx, qword ptr [rip + 0x260eb15]          ; .data 0x3bc4950, hash 3066041920
015B5E3B  48 8B 08                         mov     rcx, qword ptr [rax]
015B5E3E  48 8B 01                         mov     rax, qword ptr [rcx]
015B5E41  FF 50 08                         call    qword ptr [rax + 8]
015B5E44  48 8B C8                         mov     rcx, rax
015B5E47  48 8B 10                         mov     rdx, qword ptr [rax]
015B5E4A  FF 92 80 02 00 00                call    qword ptr [rdx + 0x280]
015B5E50  48 8B 53 48                      mov     rdx, qword ptr [rbx + 0x48]
015B5E54  48 8B C8                         mov     rcx, rax
015B5E57  4C 8B 00                         mov     r8, qword ptr [rax]
015B5E5A  41 FF 50 08                      call    qword ptr [r8 + 8]
015B5E5E  41 B0 01                         mov     r8b, 1
015B5E61  BA 01 00 00 00                   mov     edx, 1
015B5E66  48 8B CB                         mov     rcx, rbx
015B5E69  E8 12 F0 12 FF                   call    0x6e4e80                                  ; kToggleVehiclePhysicsHash
015B5E6E  48 8B 8B D0 02 00 00             mov     rcx, qword ptr [rbx + 0x2d0]
015B5E75  48 85 C9                         test    rcx, rcx
015B5E78  74 06                            je      0x15b5e80
015B5E7A  48 8B 11                         mov     rdx, qword ptr [rcx]
015B5E7D  FF 52 78                         call    qword ptr [rdx + 0x78]
015B5E80  B0 01                            mov     al, 1
015B5E82  48 83 C4 20                      add     rsp, 0x20
015B5E86  5B                               pop     rbx
015B5E87  C3                               ret
```

### kToggleVehiclePhysicsHash

`void (vehicle::BaseObject*, why, isMoved)`: sets or clears one reason for the physics not to simulate a vehicle.

| | |
|---|---|
| Source | `native\src\Vehicles.cpp:33` |
| Hash | 2592348558 |
| Secondary hash | `99bbce8c9cb636ddf00ed1af9c021c3cac3206244cafb79c2b08f4102bd3f10e` |
| Address list | `0001:006e3e80` |
| RVA | `0x6E4E80` (`0x1406E4E80` at the preferred base) |
| Size | 475 bytes, 122 instructions |

Signature, at the function's start + 0x0:

```
48 8B C4 48 89 58 08 48 89 68 10 48 89 70 18 48 89 78 20 41 54 41 56 41 57 48 83 EC 30 44 8B B9
```

```asm
006E4E80  48 8B C4                         mov     rax, rsp
006E4E83  48 89 58 08                      mov     qword ptr [rax + 8], rbx
006E4E87  48 89 68 10                      mov     qword ptr [rax + 0x10], rbp
006E4E8B  48 89 70 18                      mov     qword ptr [rax + 0x18], rsi
006E4E8F  48 89 78 20                      mov     qword ptr [rax + 0x20], rdi
006E4E93  41 54                            push    r12
006E4E95  41 56                            push    r14
006E4E97  41 57                            push    r15
006E4E99  48 83 EC 30                      sub     rsp, 0x30
006E4E9D  44 8B B9 60 02 00 00             mov     r15d, dword ptr [rcx + 0x260]
006E4EA4  45 33 E4                         xor     r12d, r12d
006E4EA7  45 8A F0                         mov     r14b, r8b
006E4EAA  8B EA                            mov     ebp, edx
006E4EAC  48 8B F1                         mov     rsi, rcx
006E4EAF  45 84 C0                         test    r8b, r8b
006E4EB2  0F 84 2D 01 00 00                je      0x6e4fe5
006E4EB8  8B C2                            mov     eax, edx
006E4EBA  F7 D0                            not     eax
006E4EBC  41 23 C7                         and     eax, r15d
006E4EBF  89 81 60 02 00 00                mov     dword ptr [rcx + 0x260], eax
006E4EC5  44 3B F8                         cmp     r15d, eax
006E4EC8  75 1F                            jne     0x6e4ee9
006E4ECA  48 8B 5C 24 50                   mov     rbx, qword ptr [rsp + 0x50]
006E4ECF  48 8B 6C 24 58                   mov     rbp, qword ptr [rsp + 0x58]
006E4ED4  48 8B 74 24 60                   mov     rsi, qword ptr [rsp + 0x60]
006E4ED9  48 8B 7C 24 68                   mov     rdi, qword ptr [rsp + 0x68]
006E4EDE  48 83 C4 30                      add     rsp, 0x30
006E4EE2  41 5F                            pop     r15
006E4EE4  41 5E                            pop     r14
006E4EE6  41 5C                            pop     r12
006E4EE8  C3                               ret
006E4EE9  48 8B 89 D0 02 00 00             mov     rcx, qword ptr [rcx + 0x2d0]
006E4EF0  48 85 C9                         test    rcx, rcx
006E4EF3  74 2A                            je      0x6e4f1f
006E4EF5  48 8B 01                         mov     rax, qword ptr [rcx]
006E4EF8  FF 50 70                         call    qword ptr [rax + 0x70]
006E4EFB  48 8B 86 D0 02 00 00             mov     rax, qword ptr [rsi + 0x2d0]
006E4F02  0F 57 C9                         xorps   xmm1, xmm1
006E4F05  8B 9E 60 02 00 00                mov     ebx, dword ptr [rsi + 0x260]
006E4F0B  48 8B 78 68                      mov     rdi, qword ptr [rax + 0x68]
006E4F0F  48 8B CF                         mov     rcx, rdi
006E4F12  E8 21 58 E5 FF                   call    0x53a738                                  ; hash 3526693378
006E4F17  85 DB                            test    ebx, ebx
006E4F19  0F 94 C0                         sete    al
006E4F1C  88 47 08                         mov     byte ptr [rdi + 8], al
006E4F1F  48 8B 86 F8 02 00 00             mov     rax, qword ptr [rsi + 0x2f8]
006E4F26  0F 57 C0                         xorps   xmm0, xmm0
006E4F29  F3 0F 7F 44 24 20                movdqu  xmmword ptr [rsp + 0x20], xmm0
006E4F2F  48 85 C0                         test    rax, rax
006E4F32  74 41                            je      0x6e4f75
006E4F34  8B 00                            mov     eax, dword ptr [rax]
006E4F36  85 C0                            test    eax, eax
006E4F38  74 3B                            je      0x6e4f75
006E4F3A  48 8B 96 F8 02 00 00             mov     rdx, qword ptr [rsi + 0x2f8]
006E4F41  8D 48 01                         lea     ecx, [rax + 1]
006E4F44  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
006E4F48  48 8B 86 F8 02 00 00             mov     rax, qword ptr [rsi + 0x2f8]
006E4F4F  0F 85 AD EC DC 01                jne     0x24b3c02
006E4F55  48 8B 8E F0 02 00 00             mov     rcx, qword ptr [rsi + 0x2f0]
006E4F5C  48 89 4C 24 20                   mov     qword ptr [rsp + 0x20], rcx
006E4F61  48 89 44 24 28                   mov     qword ptr [rsp + 0x28], rax
006E4F66  48 85 C9                         test    rcx, rcx
006E4F69  74 0A                            je      0x6e4f75
006E4F6B  45 8A C6                         mov     r8b, r14b
006E4F6E  8B D5                            mov     edx, ebp
006E4F70  E8 E3 C6 EA FF                   call    0x591658                                  ; hash 2421431546
006E4F75  48 8D 4C 24 20                   lea     rcx, [rsp + 0x20]
006E4F7A  E8 05 42 AA FF                   call    0x189184                                  ; hash 2044403603, 497950337, 1176446064, ...
006E4F7F  48 8B 8E 38 05 00 00             mov     rcx, qword ptr [rsi + 0x538]
006E4F86  BB 80 00 00 00                   mov     ebx, 0x80
006E4F8B  48 85 C9                         test    rcx, rcx
006E4F8E  74 11                            je      0x6e4fa1
006E4F90  83 FD 10                         cmp     ebp, 0x10
006E4F93  0F 84 88 00 00 00                je      0x6e5021
006E4F99  3B EB                            cmp     ebp, ebx
006E4F9B  0F 84 A4 00 00 00                je      0x6e5045
006E4FA1  45 85 FF                         test    r15d, r15d
006E4FA4  75 49                            jne     0x6e4fef
006E4FA6  45 84 F6                         test    r14b, r14b
006E4FA9  0F 85 1B FF FF FF                jne     0x6e4eca
006E4FAF  8D 45 E0                         lea     eax, [rbp - 0x20]
006E4FB2  A9 DF FF FF FF                   test    eax, 0xffffffdf
006E4FB7  0F 85 0D FF FF FF                jne     0x6e4eca
006E4FBD  48 8B 8E D8 02 00 00             mov     rcx, qword ptr [rsi + 0x2d8]
006E4FC4  4C 89 21                         mov     qword ptr [rcx], r12
006E4FC7  4C 89 61 08                      mov     qword ptr [rcx + 8], r12
006E4FCB  4C 89 61 10                      mov     qword ptr [rcx + 0x10], r12
006E4FCF  4C 89 61 18                      mov     qword ptr [rcx + 0x18], r12
006E4FD3  4C 89 61 20                      mov     qword ptr [rcx + 0x20], r12
006E4FD7  4C 89 61 28                      mov     qword ptr [rcx + 0x28], r12
006E4FDB  E8 8C 8A B2 FF                   call    0x20da6c                                  ; hash 593628708
006E4FE0  E9 E5 FE FF FF                   jmp     0x6e4eca
006E4FE5  41 8B C7                         mov     eax, r15d
006E4FE8  0B C5                            or      eax, ebp
006E4FEA  E9 D0 FE FF FF                   jmp     0x6e4ebf
006E4FEF  8B 86 60 02 00 00                mov     eax, dword ptr [rsi + 0x260]
006E4FF5  85 C0                            test    eax, eax
006E4FF7  74 3E                            je      0x6e5037
006E4FF9  4C 39 A6 D0 02 00 00             cmp     qword ptr [rsi + 0x2d0], r12
006E5000  74 A4                            je      0x6e4fa6
006E5002  45 84 F6                         test    r14b, r14b
006E5005  0F 85 BF FE FF FF                jne     0x6e4eca
006E500B  A8 60                            test    al, 0x60
006E500D  74 A0                            je      0x6e4faf
006E500F  83 FD 08                         cmp     ebp, 8
006E5012  0F 84 38 EC DC 01                je      0x24b3c50
006E5018  3B EB                            cmp     ebp, ebx
006E501A  75 93                            jne     0x6e4faf
006E501C  E9 2F EC DC 01                   jmp     0x24b3c50
006E5021  8B 96 60 02 00 00                mov     edx, dword ptr [rsi + 0x260]
006E5027  C1 EA 04                         shr     edx, 4
006E502A  80 E2 01                         and     dl, 1
006E502D  E8 76 75 CE 00                   call    0x13cc5a8                                 ; hash 3095531879
006E5032  E9 6A FF FF FF                   jmp     0x6e4fa1
006E5037  83 FD 08                         cmp     ebp, 8
006E503A  0F 85 66 FF FF FF                jne     0x6e4fa6
006E5040  E9 D1 EB DC 01                   jmp     0x24b3c16
006E5045  8B 96 60 02 00 00                mov     edx, dword ptr [rsi + 0x260]
006E504B  C1 EA 07                         shr     edx, 7
006E504E  80 E2 01                         and     dl, 1
006E5051  E8 12 DF 1B 01                   call    0x18a2f68                                 ; hash 149164804
006E5056  E9 46 FF FF FF                   jmp     0x6e4fa1
```

### kRotateCameraHash

`game::FPPCameraComponent::Rotate(float, float, float, float, float, bool)`: rotates the first-person camera. Hooked.

| | |
|---|---|
| Source | `native\src\View.cpp:23` |
| Hash | 2531201123 |
| Secondary hash | `b48659572bf3a0d33cb13d3b5d9f708a9baed93464fee8d3ab92d9c304850f77` |
| Address list | `0001:0039ba70` |
| RVA | `0x39CA70` (`0x14039CA70` at the preferred base) |
| Size | 532 bytes, 114 instructions |

Signature, at the function's start + 0x0:

```
48 8B C4 48 89 58 08 48 89 78 10 55 48 8D 68 D8 48 81 EC 20 01 00 00 80 B9 ?? ?? ?? ?? 00
```

```asm
0039CA70  48 8B C4                         mov     rax, rsp
0039CA73  48 89 58 08                      mov     qword ptr [rax + 8], rbx
0039CA77  48 89 78 10                      mov     qword ptr [rax + 0x10], rdi
0039CA7B  55                               push    rbp
0039CA7C  48 8D 68 D8                      lea     rbp, [rax - 0x28]
0039CA80  48 81 EC 20 01 00 00             sub     rsp, 0x120
0039CA87  80 B9 D8 04 00 00 00             cmp     byte ptr [rcx + 0x4d8], 0
0039CA8E  48 8B F9                         mov     rdi, rcx
0039CA91  0F 29 70 E8                      movaps  xmmword ptr [rax - 0x18], xmm6
0039CA95  0F 29 78 D8                      movaps  xmmword ptr [rax - 0x28], xmm7
0039CA99  0F 28 FB                         movaps  xmm7, xmm3
0039CA9C  44 0F 29 40 C8                   movaps  xmmword ptr [rax - 0x38], xmm8
0039CAA1  44 0F 28 C2                      movaps  xmm8, xmm2
0039CAA5  44 0F 29 48 B8                   movaps  xmmword ptr [rax - 0x48], xmm9
0039CAAA  44 0F 29 50 A8                   movaps  xmmword ptr [rax - 0x58], xmm10
0039CAAF  44 0F 29 58 98                   movaps  xmmword ptr [rax - 0x68], xmm11
0039CAB4  44 0F 29 60 88                   movaps  xmmword ptr [rax - 0x78], xmm12
0039CAB9  44 0F 29 A8 78 FF FF FF          movaps  xmmword ptr [rax - 0x88], xmm13
0039CAC1  44 0F 28 E9                      movaps  xmm13, xmm1
0039CAC5  0F 85 1D 01 00 00                jne     0x39cbe8
0039CACB  83 A1 3C 04 00 00 00             and     dword ptr [rcx + 0x43c], 0
0039CAD2  4C 8D 81 30 04 00 00             lea     r8, [rcx + 0x430]
0039CAD9  48 8D 91 2C 04 00 00             lea     rdx, [rcx + 0x42c]
0039CAE0  E8 E7 0C 26 00                   call    0x5fd7cc                                  ; hash 2397508840
0039CAE5  80 BF F5 03 00 00 00             cmp     byte ptr [rdi + 0x3f5], 0
0039CAEC  0F 85 58 01 00 00                jne     0x39cc4a
0039CAF2  41 0F 28 CD                      movaps  xmm1, xmm13
0039CAF6  48 8B CF                         mov     rcx, rdi
0039CAF9  E8 9E 01 00 00                   call    0x39cc9c                                  ; hash 4126413473
0039CAFE  80 BF F6 03 00 00 00             cmp     byte ptr [rdi + 0x3f6], 0
0039CB05  0F 57 F6                         xorps   xmm6, xmm6
0039CB08  0F 85 17 01 00 00                jne     0x39cc25
0039CB0E  80 7D 60 00                      cmp     byte ptr [rbp + 0x60], 0
0039CB12  45 0F 57 C9                      xorps   xmm9, xmm9
0039CB16  F3 44 0F 10 5D 58                movss   xmm11, dword ptr [rbp + 0x58]
0039CB1C  45 0F 57 D2                      xorps   xmm10, xmm10
0039CB20  F3 44 0F 10 65 50                movss   xmm12, dword ptr [rbp + 0x50]
0039CB26  74 14                            je      0x39cb3c
0039CB28  44 0F 2E E6                      ucomiss xmm12, xmm6
0039CB2C  0F 85 1C 71 0C 02                jne     0x2463c4e
0039CB32  44 0F 2E DE                      ucomiss xmm11, xmm6
0039CB36  0F 85 12 71 0C 02                jne     0x2463c4e
0039CB3C  80 BF 09 04 00 00 00             cmp     byte ptr [rdi + 0x409], 0
0039CB43  45 0F 28 C8                      movaps  xmm9, xmm8
0039CB47  F3 44 0F 59 8F 98 04 00 00       mulss   xmm9, dword ptr [rdi + 0x498]
0039CB50  44 0F 28 D7                      movaps  xmm10, xmm7
0039CB54  F3 44 0F 59 97 9C 04 00 00       mulss   xmm10, dword ptr [rdi + 0x49c]
0039CB5D  0F 85 15 71 0C 02                jne     0x2463c78
0039CB63  48 8B 57 50                      mov     rdx, qword ptr [rdi + 0x50]
0039CB67  48 8B 82 B8 00 00 00             mov     rax, qword ptr [rdx + 0xb8]
0039CB6E  48 8B 48 10                      mov     rcx, qword ptr [rax + 0x10]
0039CB72  8A 41 40                         mov     al, byte ptr [rcx + 0x40]
0039CB75  2C 02                            sub     al, 2
0039CB77  3C 01                            cmp     al, 1
0039CB79  0F 86 C0 71 0C 02                jbe     0x2463d3f
0039CB7F  48 8B 4F 50                      mov     rcx, qword ptr [rdi + 0x50]
0039CB83  E8 FC 00 00 00                   call    0x39cc84                                  ; hash 3574141497
0039CB88  84 C0                            test    al, al
0039CB8A  75 5C                            jne     0x39cbe8
0039CB8C  0F 2F B7 B8 04 00 00             comiss  xmm6, dword ptr [rdi + 0x4b8]
0039CB93  72 53                            jb      0x39cbe8
0039CB95  38 45 60                         cmp     byte ptr [rbp + 0x60], al
0039CB98  74 14                            je      0x39cbae
0039CB9A  44 0F 2E E6                      ucomiss xmm12, xmm6
0039CB9E  0F 85 05 73 0C 02                jne     0x2463ea9
0039CBA4  44 0F 2E DE                      ucomiss xmm11, xmm6
0039CBA8  0F 85 FB 72 0C 02                jne     0x2463ea9
0039CBAE  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
0039CBB5  41 0F 28 DA                      movaps  xmm3, xmm10
0039CBB9  F3 44 0F 11 5C 24 28             movss   dword ptr [rsp + 0x28], xmm11
0039CBC0  41 0F 28 D1                      movaps  xmm2, xmm9
0039CBC4  41 0F 28 CD                      movaps  xmm1, xmm13
0039CBC8  F3 44 0F 11 64 24 20             movss   dword ptr [rsp + 0x20], xmm12
0039CBCF  48 8B CF                         mov     rcx, rdi
0039CBD2  F3 0F 11 70 78                   movss   dword ptr [rax + 0x78], xmm6
0039CBD7  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
0039CBDE  F3 0F 11 70 7C                   movss   dword ptr [rax + 0x7c], xmm6
0039CBE3  E8 74 01 00 00                   call    0x39cd5c                                  ; hash 3206811957
0039CBE8  4C 8D 9C 24 20 01 00 00          lea     r11, [rsp + 0x120]
0039CBF0  49 8B 5B 10                      mov     rbx, qword ptr [r11 + 0x10]
0039CBF4  49 8B 7B 18                      mov     rdi, qword ptr [r11 + 0x18]
0039CBF8  41 0F 28 73 F0                   movaps  xmm6, xmmword ptr [r11 - 0x10]
0039CBFD  41 0F 28 7B E0                   movaps  xmm7, xmmword ptr [r11 - 0x20]
0039CC02  45 0F 28 43 D0                   movaps  xmm8, xmmword ptr [r11 - 0x30]
0039CC07  45 0F 28 4B C0                   movaps  xmm9, xmmword ptr [r11 - 0x40]
0039CC0C  45 0F 28 53 B0                   movaps  xmm10, xmmword ptr [r11 - 0x50]
0039CC11  45 0F 28 5B A0                   movaps  xmm11, xmmword ptr [r11 - 0x60]
0039CC16  45 0F 28 63 90                   movaps  xmm12, xmmword ptr [r11 - 0x70]
0039CC1B  45 0F 28 6B 80                   movaps  xmm13, xmmword ptr [r11 - 0x80]
0039CC20  49 8B E3                         mov     rsp, r11
0039CC23  5D                               pop     rbp
0039CC24  C3                               ret
0039CC25  0F 2F B7 F8 03 00 00             comiss  xmm6, dword ptr [rdi + 0x3f8]
0039CC2C  0F 83 DC FE FF FF                jae     0x39cb0e
0039CC32  0F 28 DF                         movaps  xmm3, xmm7
0039CC35  41 0F 28 D0                      movaps  xmm2, xmm8
0039CC39  41 0F 28 CD                      movaps  xmm1, xmm13
0039CC3D  48 8B CF                         mov     rcx, rdi
0039CC40  E8 C7 09 00 00                   call    0x39d60c                                  ; hash 910037916
0039CC45  E9 C4 FE FF FF                   jmp     0x39cb0e
0039CC4A  F3 0F 10 0D 6E F8 41 03          movss   xmm1, dword ptr [rip + 0x341f86e]         ; .rdata 0x37bc4c0, hash 372969045
0039CC52  41 0F 28 C0                      movaps  xmm0, xmm8
0039CC56  F3 0F 10 15 D2 D0 41 03          movss   xmm2, dword ptr [rip + 0x341d0d2]         ; .rdata 0x37b9d30, hash 679281764
0039CC5E  0F 54 C1                         andps   xmm0, xmm1
0039CC61  0F 2F C2                         comiss  xmm0, xmm2
0039CC64  77 0F                            ja      0x39cc75
0039CC66  0F 28 C7                         movaps  xmm0, xmm7
0039CC69  0F 54 C1                         andps   xmm0, xmm1
0039CC6C  0F 2F C2                         comiss  xmm0, xmm2
0039CC6F  0F 86 7D FE FF FF                jbe     0x39caf2
0039CC75  33 D2                            xor     edx, edx
0039CC77  48 8B CF                         mov     rcx, rdi
0039CC7A  E8 F1 0A 00 00                   call    0x39d770                                  ; hash 3812364868
0039CC7F  E9 6E FE FF FF                   jmp     0x39caf2
```

### kUpdateLookHash

The caller of Rotate for the player: applies the look input of the current frame. Hooked.

| | |
|---|---|
| Source | `native\src\View.cpp:27` |
| Hash | 4250476093 |
| Secondary hash | `fa9818b46f1c817c50548266f6227a05921f81082323020eb11834d94768f463` |
| Address list | `0001:0051bfa8` |
| RVA | `0x51CFA8` (`0x14051CFA8` at the preferred base) |
| Size | 1399 bytes, 342 instructions |

Signature, at the function's start + 0x0:

```
48 8B C4 48 89 58 10 48 89 70 18 48 89 78 20 55 41 54 41 55 41 56 41 57 48 8D 68 98 48 81 EC 40 01 00 00 0F 29 70 C8 48 8B F9
```

```asm
0051CFA8  48 8B C4                         mov     rax, rsp
0051CFAB  48 89 58 10                      mov     qword ptr [rax + 0x10], rbx
0051CFAF  48 89 70 18                      mov     qword ptr [rax + 0x18], rsi
0051CFB3  48 89 78 20                      mov     qword ptr [rax + 0x20], rdi
0051CFB7  55                               push    rbp
0051CFB8  41 54                            push    r12
0051CFBA  41 55                            push    r13
0051CFBC  41 56                            push    r14
0051CFBE  41 57                            push    r15
0051CFC0  48 8D 68 98                      lea     rbp, [rax - 0x68]
0051CFC4  48 81 EC 40 01 00 00             sub     rsp, 0x140
0051CFCB  0F 29 70 C8                      movaps  xmmword ptr [rax - 0x38], xmm6
0051CFCF  48 8B F9                         mov     rdi, rcx
0051CFD2  0F 29 78 B8                      movaps  xmmword ptr [rax - 0x48], xmm7
0051CFD6  48 83 C1 50                      add     rcx, 0x50
0051CFDA  44 0F 29 40 A8                   movaps  xmmword ptr [rax - 0x58], xmm8
0051CFDF  48 8B F2                         mov     rsi, rdx
0051CFE2  44 0F 29 48 98                   movaps  xmmword ptr [rax - 0x68], xmm9
0051CFE7  E8 24 97 C7 FF                   call    0x196710                                  ; hash 4257357329, 1171076717, 201335192, ...
0051CFEC  84 C0                            test    al, al
0051CFEE  74 22                            je      0x51d012
0051CFF0  48 8B 52 10                      mov     rdx, qword ptr [rdx + 0x10]
0051CFF4  48 8D 4D 70                      lea     rcx, [rbp + 0x70]
0051CFF8  E8 BF 88 E4 FF                   call    0x3658bc                                  ; hash 885014530
0051CFFD  48 8B D0                         mov     rdx, rax
0051D000  48 8D 4F 50                      lea     rcx, [rdi + 0x50]
0051D004  E8 47 9A E4 FF                   call    0x366a50                                  ; hash 700655484
0051D009  48 8D 4D 70                      lea     rcx, [rbp + 0x70]
0051D00D  E8 2A 88 3F 00                   call    0x91583c                                  ; hash 4077003773
0051D012  4C 8D 77 78                      lea     r14, [rdi + 0x78]
0051D016  49 8B CE                         mov     rcx, r14
0051D019  E8 F2 96 C7 FF                   call    0x196710                                  ; hash 4257357329, 1171076717, 201335192, ...
0051D01E  84 C0                            test    al, al
0051D020  74 23                            je      0x51d045
0051D022  48 8B 4E 18                      mov     rcx, qword ptr [rsi + 0x18]
0051D026  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
0051D02B  E8 BC FC 36 00                   call    0x88ccec                                  ; hash 4162660434
0051D030  48 8B D0                         mov     rdx, rax
0051D033  49 8B CE                         mov     rcx, r14
0051D036  E8 F9 41 D1 FF                   call    0x231234                                  ; hash 556995061, 3233027253, 288822800, ...
0051D03B  48 8D 4C 24 50                   lea     rcx, [rsp + 0x50]
0051D040  E8 3B 9B C7 FF                   call    0x196b80                                  ; hash 3782152756, 2325221405, 3299021180, ...
0051D045  48 8D 5F 68                      lea     rbx, [rdi + 0x68]
0051D049  48 8B CB                         mov     rcx, rbx
0051D04C  E8 BF 96 C7 FF                   call    0x196710                                  ; hash 4257357329, 1171076717, 201335192, ...
0051D051  84 C0                            test    al, al
0051D053  74 23                            je      0x51d078
0051D055  48 8B 4E 18                      mov     rcx, qword ptr [rsi + 0x18]
0051D059  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
0051D05E  E8 D9 E5 FF FF                   call    0x51b63c                                  ; hash 113648450
0051D063  48 8B D0                         mov     rdx, rax
0051D066  48 8B CB                         mov     rcx, rbx
0051D069  E8 C6 41 D1 FF                   call    0x231234                                  ; hash 556995061, 3233027253, 288822800, ...
0051D06E  48 8D 4C 24 50                   lea     rcx, [rsp + 0x50]
0051D073  E8 08 9B C7 FF                   call    0x196b80                                  ; hash 3782152756, 2325221405, 3299021180, ...
0051D078  48 8B 0B                         mov     rcx, qword ptr [rbx]
0051D07B  48 8B 01                         mov     rax, qword ptr [rcx]
0051D07E  FF 90 40 03 00 00                call    qword ptr [rax + 0x340]
0051D084  4C 8D 7F 58                      lea     r15, [rdi + 0x58]
0051D088  49 8B CF                         mov     rcx, r15
0051D08B  E8 80 96 C7 FF                   call    0x196710                                  ; hash 4257357329, 1171076717, 201335192, ...
0051D090  84 C0                            test    al, al
0051D092  74 23                            je      0x51d0b7
0051D094  48 8B 4E 18                      mov     rcx, qword ptr [rsi + 0x18]
0051D098  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
0051D09D  E8 42 B7 EA FF                   call    0x3c87e4                                  ; hash 24913402
0051D0A2  48 8B D0                         mov     rdx, rax
0051D0A5  49 8B CF                         mov     rcx, r15
0051D0A8  E8 87 41 D1 FF                   call    0x231234                                  ; hash 556995061, 3233027253, 288822800, ...
0051D0AD  48 8D 4C 24 50                   lea     rcx, [rsp + 0x50]
0051D0B2  E8 C9 9A C7 FF                   call    0x196b80                                  ; hash 3782152756, 2325221405, 3299021180, ...
0051D0B7  4C 8D A7 A8 00 00 00             lea     r12, [rdi + 0xa8]
0051D0BE  49 8B CC                         mov     rcx, r12
0051D0C1  E8 4A 96 C7 FF                   call    0x196710                                  ; hash 4257357329, 1171076717, 201335192, ...
0051D0C6  84 C0                            test    al, al
0051D0C8  74 23                            je      0x51d0ed
0051D0CA  48 8B 4E 18                      mov     rcx, qword ptr [rsi + 0x18]
0051D0CE  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
0051D0D3  E8 24 86 E4 FF                   call    0x3656fc                                  ; hash 4266798268
0051D0D8  48 8B D0                         mov     rdx, rax
0051D0DB  49 8B CC                         mov     rcx, r12
0051D0DE  E8 8D 04 CA FF                   call    0x1bd570                                  ; hash 2379748314, 1287131836, 423774897, ...
0051D0E3  48 8D 4C 24 50                   lea     rcx, [rsp + 0x50]
0051D0E8  E8 F3 0A C8 FF                   call    0x19dbe0                                  ; hash 2195525685, 4201715876, 3228832065, ...
0051D0ED  48 8D 9F 88 00 00 00             lea     rbx, [rdi + 0x88]
0051D0F4  48 8B CB                         mov     rcx, rbx
0051D0F7  E8 14 96 C7 FF                   call    0x196710                                  ; hash 4257357329, 1171076717, 201335192, ...
0051D0FC  84 C0                            test    al, al
0051D0FE  74 23                            je      0x51d123
0051D100  48 8B 4E 18                      mov     rcx, qword ptr [rsi + 0x18]
0051D104  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
0051D109  E8 66 91 62 00                   call    0xb46274                                  ; hash 4176160206
0051D10E  48 8B D0                         mov     rdx, rax
0051D111  48 8B CB                         mov     rcx, rbx
0051D114  E8 57 04 CA FF                   call    0x1bd570                                  ; hash 2379748314, 1287131836, 423774897, ...
0051D119  48 8D 4C 24 50                   lea     rcx, [rsp + 0x50]
0051D11E  E8 BD 0A C8 FF                   call    0x19dbe0                                  ; hash 2195525685, 4201715876, 3228832065, ...
0051D123  48 8B CB                         mov     rcx, rbx
0051D126  E8 55 A1 C7 FF                   call    0x197280                                  ; hash 3657440685, 359013987, 1130308041, ...
0051D12B  84 C0                            test    al, al
0051D12D  74 14                            je      0x51d143
0051D12F  48 8B 0B                         mov     rcx, qword ptr [rbx]
0051D132  48 8B 01                         mov     rax, qword ptr [rcx]
0051D135  FF 90 D0 01 00 00                call    qword ptr [rax + 0x1d0]
0051D13B  84 C0                            test    al, al
0051D13D  0F 85 A7 03 00 00                jne     0x51d4ea
0051D143  49 8B CE                         mov     rcx, r14
0051D146  E8 35 A1 C7 FF                   call    0x197280                                  ; hash 3657440685, 359013987, 1130308041, ...
0051D14B  84 C0                            test    al, al
0051D14D  74 23                            je      0x51d172
0051D14F  49 8B 0E                         mov     rcx, qword ptr [r14]
0051D152  48 8B 56 10                      mov     rdx, qword ptr [rsi + 0x10]
0051D156  4C 8B 05 BB B1 CB 03             mov     r8, qword ptr [rip + 0x3cbb1bb]           ; .data 0x41d8318, hash 2455181486
0051D15D  48 8B 01                         mov     rax, qword ptr [rcx]
0051D160  48 8B 52 48                      mov     rdx, qword ptr [rdx + 0x48]
0051D164  FF 90 18 02 00 00                call    qword ptr [rax + 0x218]
0051D16A  84 C0                            test    al, al
0051D16C  0F 85 78 03 00 00                jne     0x51d4ea
0051D172  4C 8D AF B8 00 00 00             lea     r13, [rdi + 0xb8]
0051D179  49 8B CD                         mov     rcx, r13
0051D17C  48 8D 55 90                      lea     rdx, [rbp - 0x70]
0051D180  E8 03 C5 C6 FF                   call    0x189688                                  ; hash 1650203548, 1228743702, 1021848434, ...
0051D185  48 8B 46 08                      mov     rax, qword ptr [rsi + 8]
0051D189  48 8D 55 D0                      lea     rdx, [rbp - 0x30]
0051D18D  48 8B 4E 18                      mov     rcx, qword ptr [rsi + 0x18]
0051D191  45 0F 57 C9                      xorps   xmm9, xmm9
0051D195  4C 8B 76 10                      mov     r14, qword ptr [rsi + 0x10]
0051D199  83 65 C0 00                      and     dword ptr [rbp - 0x40], 0
0051D19D  F3 44 0F 10 00                   movss   xmm8, dword ptr [rax]
0051D1A2  83 64 24 70 00                   and     dword ptr [rsp + 0x70], 0
0051D1A7  83 64 24 40 00                   and     dword ptr [rsp + 0x40], 0
0051D1AC  83 64 24 44 00                   and     dword ptr [rsp + 0x44], 0
0051D1B1  83 64 24 48 00                   and     dword ptr [rsp + 0x48], 0
0051D1B6  83 65 80 00                      and     dword ptr [rbp - 0x80], 0
0051D1BA  83 65 84 00                      and     dword ptr [rbp - 0x7c], 0
0051D1BE  83 65 88 00                      and     dword ptr [rbp - 0x78], 0
0051D1C2  83 64 24 60 00                   and     dword ptr [rsp + 0x60], 0
0051D1C7  83 64 24 64 00                   and     dword ptr [rsp + 0x64], 0
0051D1CC  83 64 24 68 00                   and     dword ptr [rsp + 0x68], 0
0051D1D1  E8 66 E4 FF FF                   call    0x51b63c                                  ; hash 113648450
0051D1D6  0F 28 0D C3 E5 29 03             movaps  xmm1, xmmword ptr [rip + 0x329e5c3]       ; .rdata 0x37bb7a0, hash 3176532114
0051D1DD  48 8D 4D A0                      lea     rcx, [rbp - 0x60]
0051D1E1  4C 8B 55 D0                      mov     r10, qword ptr [rbp - 0x30]
0051D1E5  0F 57 C0                         xorps   xmm0, xmm0
0051D1E8  0F 29 45 E0                      movaps  xmmword ptr [rbp - 0x20], xmm0
0051D1EC  0F 29 4D F0                      movaps  xmmword ptr [rbp - 0x10], xmm1
0051D1F0  49 8B 02                         mov     rax, qword ptr [r10]
0051D1F3  4C 8B 88 28 02 00 00             mov     r9, qword ptr [rax + 0x228]
0051D1FA  E8 75 DD C6 FF                   call    0x18af74                                  ; hash 784995244, 1739001683, 1524371127, ...
0051D1FF  4C 8B C0                         mov     r8, rax
0051D202  48 8D 55 E0                      lea     rdx, [rbp - 0x20]
0051D206  49 8B CA                         mov     rcx, r10
0051D209  41 FF D1                         call    r9
0051D20C  48 8B 5D 90                      mov     rbx, qword ptr [rbp - 0x70]
0051D210  48 8B CB                         mov     rcx, rbx
0051D213  E8 08 03 00 00                   call    0x51d520                                  ; hash 3833926230
0051D218  84 C0                            test    al, al
0051D21A  74 0B                            je      0x51d227
0051D21C  48 8D 4D E0                      lea     rcx, [rbp - 0x20]
0051D220  E8 5B E1 0F 02                   call    0x261b380                                 ; hash 3061844751
0051D225  EB 08                            jmp     0x51d22f
0051D227  49 8B CE                         mov     rcx, r14
0051D22A  E8 25 6C E9 FF                   call    0x3b3e54                                  ; hash 3279883125
0051D22F  48 8D 4D E0                      lea     rcx, [rbp - 0x20]
0051D233  F3 0F 11 44 24 78                movss   dword ptr [rsp + 0x78], xmm0
0051D239  E8 36 E1 0F 02                   call    0x261b374                                 ; hash 3479309270
0051D23E  48 8B CB                         mov     rcx, rbx
0051D241  F3 0F 11 44 24 74                movss   dword ptr [rsp + 0x74], xmm0
0051D247  E8 84 30 A4 00                   call    0xf602d0                                  ; hash 3334280812
0051D24C  0F 54 05 6D F2 29 03             andps   xmm0, xmmword ptr [rip + 0x329f26d]       ; .rdata 0x37bc4c0, hash 372969045
0051D253  0F 2F 05 36 C5 29 03             comiss  xmm0, dword ptr [rip + 0x329c536]         ; .rdata 0x37b9790, hash 653198378
0051D25A  76 2E                            jbe     0x51d28a
0051D25C  80 BB D9 04 00 00 00             cmp     byte ptr [rbx + 0x4d9], 0
0051D263  75 25                            jne     0x51d28a
0051D265  4C 8D 4D 90                      lea     r9, [rbp - 0x70]
0051D269  4C 8B C6                         mov     r8, rsi
0051D26C  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
0051D271  48 8B CF                         mov     rcx, rdi
0051D274  E8 6F B4 88 00                   call    0xda86e8                                  ; hash 1922512495
0051D279  F2 0F 10 00                      movsd   xmm0, qword ptr [rax]
0051D27D  F2 0F 11 44 24 40                movsd   qword ptr [rsp + 0x40], xmm0
0051D283  8B 40 08                         mov     eax, dword ptr [rax + 8]
0051D286  89 44 24 48                      mov     dword ptr [rsp + 0x48], eax
0051D28A  49 8B 0C 24                      mov     rcx, qword ptr [r12]
0051D28E  4C 8D 44 24 40                   lea     r8, [rsp + 0x40]
0051D293  48 8B 56 08                      mov     rdx, qword ptr [rsi + 8]
0051D297  48 8B 01                         mov     rax, qword ptr [rcx]
0051D29A  FF 90 B0 01 00 00                call    qword ptr [rax + 0x1b0]
0051D2A0  48 8B 47 10                      mov     rax, qword ptr [rdi + 0x10]
0051D2A4  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
0051D2A9  48 8B 48 58                      mov     rcx, qword ptr [rax + 0x58]
0051D2AD  E8 3E B0 C7 FF                   call    0x1982f0                                  ; hash 1199904754, 2190611637, 23143289, ...
0051D2B2  48 8B D0                         mov     rdx, rax
0051D2B5  48 8D 4D B0                      lea     rcx, [rbp - 0x50]
0051D2B9  E8 82 5D D6 FF                   call    0x283040                                  ; hash 1627005846
0051D2BE  48 8D 4C 24 50                   lea     rcx, [rsp + 0x50]
0051D2C3  E8 98 3A D6 FF                   call    0x280d60                                  ; hash 3798341630, 4037282931
0051D2C8  48 8D 55 A0                      lea     rdx, [rbp - 0x60]
0051D2CC  49 8B CD                         mov     rcx, r13
0051D2CF  E8 B4 C3 C6 FF                   call    0x189688                                  ; hash 1650203548, 1228743702, 1021848434, ...
0051D2D4  48 8B 4D D0                      mov     rcx, qword ptr [rbp - 0x30]
0051D2D8  48 8B D8                         mov     rbx, rax
0051D2DB  48 8B 11                         mov     rdx, qword ptr [rcx]
0051D2DE  4C 8B 82 10 02 00 00             mov     r8, qword ptr [rdx + 0x210]
0051D2E5  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
0051D2EA  41 FF D0                         call    r8
0051D2ED  48 8B D3                         mov     rdx, rbx
0051D2F0  48 8B C8                         mov     rcx, rax
0051D2F3  E8 B8 23 F6 FF                   call    0x47f6b0                                  ; hash 2327455738, 1811622750, 1104294921, ...
0051D2F8  48 8D 4C 24 50                   lea     rcx, [rsp + 0x50]
0051D2FD  8A D8                            mov     bl, al
0051D2FF  E8 3C BA C8 FF                   call    0x1a8d40                                  ; hash 2192643332, 2440368243, 702549582, ...
0051D304  48 8D 4D A0                      lea     rcx, [rbp - 0x60]
0051D308  E8 D3 08 C8 FF                   call    0x19dbe0                                  ; hash 2195525685, 4201715876, 3228832065, ...
0051D30D  84 DB                            test    bl, bl
0051D30F  74 36                            je      0x51d347
0051D311  4D 8B 17                         mov     r10, qword ptr [r15]
0051D314  48 8D 55 B0                      lea     rdx, [rbp - 0x50]
0051D318  48 8D 4D A0                      lea     rcx, [rbp - 0x60]
0051D31C  49 8B 02                         mov     rax, qword ptr [r10]
0051D31F  4C 8B 88 F0 02 00 00             mov     r9, qword ptr [rax + 0x2f0]
0051D326  E8 35 C4 C6 FF                   call    0x189760                                  ; hash 3624613702, 2757775880, 112279135, ...
0051D32B  48 8D 4C 24 40                   lea     rcx, [rsp + 0x40]
0051D330  41 0F 28 D8                      movaps  xmm3, xmm8
0051D334  48 89 4C 24 20                   mov     qword ptr [rsp + 0x20], rcx
0051D339  4C 8D 44 24 70                   lea     r8, [rsp + 0x70]
0051D33E  49 8B CA                         mov     rcx, r10
0051D341  48 8B D0                         mov     rdx, rax
0051D344  41 FF D1                         call    r9
0051D347  4D 8B 17                         mov     r10, qword ptr [r15]
0051D34A  48 8D 55 B0                      lea     rdx, [rbp - 0x50]
0051D34E  48 8D 4D A0                      lea     rcx, [rbp - 0x60]
0051D352  49 8B 02                         mov     rax, qword ptr [r10]
0051D355  4C 8B 88 E8 02 00 00             mov     r9, qword ptr [rax + 0x2e8]
0051D35C  E8 FF C3 C6 FF                   call    0x189760                                  ; hash 3624613702, 2757775880, 112279135, ...
0051D361  48 8D 4C 24 40                   lea     rcx, [rsp + 0x40]
0051D366  41 0F 28 D8                      movaps  xmm3, xmm8
0051D36A  48 89 4C 24 28                   mov     qword ptr [rsp + 0x28], rcx
0051D36F  4C 8D 44 24 70                   lea     r8, [rsp + 0x70]
0051D374  48 8D 4C 24 60                   lea     rcx, [rsp + 0x60]
0051D379  48 8B D0                         mov     rdx, rax
0051D37C  48 89 4C 24 20                   mov     qword ptr [rsp + 0x20], rcx
0051D381  49 8B CA                         mov     rcx, r10
0051D384  41 FF D1                         call    r9
0051D387  4D 8B 1F                         mov     r11, qword ptr [r15]
0051D38A  48 8D 55 B0                      lea     rdx, [rbp - 0x50]
0051D38E  48 8D 4D A0                      lea     rcx, [rbp - 0x60]
0051D392  49 8B 03                         mov     rax, qword ptr [r11]
0051D395  4C 8B 90 50 03 00 00             mov     r10, qword ptr [rax + 0x350]
0051D39C  E8 BF C3 C6 FF                   call    0x189760                                  ; hash 3624613702, 2757775880, 112279135, ...
0051D3A1  48 8B D0                         mov     rdx, rax
0051D3A4  4C 8D 4C 24 40                   lea     r9, [rsp + 0x40]
0051D3A9  4C 8D 45 80                      lea     r8, [rbp - 0x80]
0051D3AD  49 8B CB                         mov     rcx, r11
0051D3B0  41 FF D2                         call    r10
0051D3B3  48 8D 8F 98 00 00 00             lea     rcx, [rdi + 0x98]
0051D3BA  E8 C1 9E C7 FF                   call    0x197280                                  ; hash 3657440685, 359013987, 1130308041, ...
0051D3BF  84 C0                            test    al, al
0051D3C1  74 1C                            je      0x51d3df
0051D3C3  48 8B 09                         mov     rcx, qword ptr [rcx]
0051D3C6  48 8B 01                         mov     rax, qword ptr [rcx]
0051D3C9  FF 90 E0 01 00 00                call    qword ptr [rax + 0x1e0]
0051D3CF  4C 8D 44 24 40                   lea     r8, [rsp + 0x40]
0051D3D4  49 8B D6                         mov     rdx, r14
0051D3D7  48 8B C8                         mov     rcx, rax
0051D3DA  E8 85 BF 92 00                   call    0xe49364                                  ; hash 1231103033
0051D3DF  F3 0F 10 7D 84                   movss   xmm7, dword ptr [rbp - 0x7c]
0051D3E4  F3 0F 10 75 88                   movss   xmm6, dword ptr [rbp - 0x78]
0051D3E9  F3 0F 58 7C 24 44                addss   xmm7, dword ptr [rsp + 0x44]
0051D3EF  F3 0F 58 74 24 48                addss   xmm6, dword ptr [rsp + 0x48]
0051D3F5  48 8B 4D 90                      mov     rcx, qword ptr [rbp - 0x70]
0051D3F9  F3 0F 11 7D C4                   movss   dword ptr [rbp - 0x3c], xmm7
0051D3FE  F3 0F 11 75 C8                   movss   dword ptr [rbp - 0x38], xmm6
0051D403  E8 18 01 00 00                   call    0x51d520                                  ; hash 3833926230
0051D408  0F 28 D6                         movaps  xmm2, xmm6
0051D40B  0F 28 CF                         movaps  xmm1, xmm7
0051D40E  84 C0                            test    al, al
0051D410  74 27                            je      0x51d439
0051D412  E8 C5 D2 2C 00                   call    0x7ea6dc                                  ; hash 3956283110
0051D417  F3 0F 10 54 24 68                movss   xmm2, dword ptr [rsp + 0x68]
0051D41D  F3 0F 10 44 24 64                movss   xmm0, dword ptr [rsp + 0x64]
0051D423  C6 44 24 30 01                   mov     byte ptr [rsp + 0x30], 1
0051D428  F3 0F 11 44 24 28                movss   dword ptr [rsp + 0x28], xmm0
0051D42E  F3 0F 11 54 24 20                movss   dword ptr [rsp + 0x20], xmm2
0051D434  0F 28 D6                         movaps  xmm2, xmm6
0051D437  EB 44                            jmp     0x51d47d
0051D439  F3 0F 58 54 24 68                addss   xmm2, dword ptr [rsp + 0x68]
0051D43F  E8 98 D2 2C 00                   call    0x7ea6dc                                  ; hash 3956283110
0051D444  48 8B 8F C8 00 00 00             mov     rcx, qword ptr [rdi + 0xc8]
0051D44B  48 8B 01                         mov     rax, qword ptr [rcx]
0051D44E  FF 10                            call    qword ptr [rax]
0051D450  F3 0F 58 74 24 68                addss   xmm6, dword ptr [rsp + 0x68]
0051D456  C6 44 24 30 01                   mov     byte ptr [rsp + 0x30], 1
0051D45B  0F 57 D2                         xorps   xmm2, xmm2
0051D45E  48 8B 48 08                      mov     rcx, qword ptr [rax + 8]
0051D462  F3 0F 11 B1 9C 00 00 00          movss   dword ptr [rcx + 0x9c], xmm6
0051D46A  F3 0F 10 44 24 64                movss   xmm0, dword ptr [rsp + 0x64]
0051D470  F3 0F 11 44 24 28                movss   dword ptr [rsp + 0x28], xmm0
0051D476  F3 44 0F 11 4C 24 20             movss   dword ptr [rsp + 0x20], xmm9
0051D47D  48 8B 4D 90                      mov     rcx, qword ptr [rbp - 0x70]
0051D481  0F 28 DF                         movaps  xmm3, xmm7
0051D484  41 0F 28 C8                      movaps  xmm1, xmm8
0051D488  E8 E3 F5 E7 FF                   call    0x39ca70                                  ; kRotateCameraHash
0051D48D  4C 8D 45 C0                      lea     r8, [rbp - 0x40]
0051D491  48 8B D6                         mov     rdx, rsi
0051D494  48 8B CF                         mov     rcx, rdi
0051D497  E8 18 C1 80 00                   call    0xd295b4                                  ; hash 3343003292
0051D49C  4D 8B 0F                         mov     r9, qword ptr [r15]
0051D49F  48 8D 55 B0                      lea     rdx, [rbp - 0x50]
0051D4A3  48 8D 4D A0                      lea     rcx, [rbp - 0x60]
0051D4A7  49 8B 01                         mov     rax, qword ptr [r9]
0051D4AA  4C 8B 80 98 02 00 00             mov     r8, qword ptr [rax + 0x298]
0051D4B1  E8 AA C2 C6 FF                   call    0x189760                                  ; hash 3624613702, 2757775880, 112279135, ...
0051D4B6  48 8B D0                         mov     rdx, rax
0051D4B9  49 8B C9                         mov     rcx, r9
0051D4BC  41 FF D0                         call    r8
0051D4BF  48 85 C0                         test    rax, rax
0051D4C2  74 0B                            je      0x51d4cf
0051D4C4  4C 8B C0                         mov     r8, rax
0051D4C7  48 8B CF                         mov     rcx, rdi
0051D4CA  E8 B1 AC D9 01                   call    0x22b8180                                 ; hash 3441175649
0051D4CF  48 8D 4D B0                      lea     rcx, [rbp - 0x50]
0051D4D3  E8 68 B8 C8 FF                   call    0x1a8d40                                  ; hash 2192643332, 2440368243, 702549582, ...
0051D4D8  48 8D 4D D0                      lea     rcx, [rbp - 0x30]
0051D4DC  E8 9F 96 C7 FF                   call    0x196b80                                  ; hash 3782152756, 2325221405, 3299021180, ...
0051D4E1  48 8D 4D 90                      lea     rcx, [rbp - 0x70]
0051D4E5  E8 F6 06 C8 FF                   call    0x19dbe0                                  ; hash 2195525685, 4201715876, 3228832065, ...
0051D4EA  4C 8D 9C 24 40 01 00 00          lea     r11, [rsp + 0x140]
0051D4F2  49 8B 5B 38                      mov     rbx, qword ptr [r11 + 0x38]
0051D4F6  49 8B 73 40                      mov     rsi, qword ptr [r11 + 0x40]
0051D4FA  49 8B 7B 48                      mov     rdi, qword ptr [r11 + 0x48]
0051D4FE  41 0F 28 73 F0                   movaps  xmm6, xmmword ptr [r11 - 0x10]
0051D503  41 0F 28 7B E0                   movaps  xmm7, xmmword ptr [r11 - 0x20]
0051D508  45 0F 28 43 D0                   movaps  xmm8, xmmword ptr [r11 - 0x30]
0051D50D  45 0F 28 4B C0                   movaps  xmm9, xmmword ptr [r11 - 0x40]
0051D512  49 8B E3                         mov     rsp, r11
0051D515  41 5F                            pop     r15
0051D517  41 5E                            pop     r14
0051D519  41 5D                            pop     r13
0051D51B  41 5C                            pop     r12
0051D51D  5D                               pop     rbp
0051D51E  C3                               ret
```

### kSetWeatherHash

`bool SetWeather(system, CName state, CName source, float blendTime, uint32_t priority)`: starts a transition to a weather state.

| | |
|---|---|
| Source | `native\src\World.cpp:117` |
| Hash | 2334794340 |
| Secondary hash | `67f27f0cd40b22a368e230a51cc6402a25c61cb4c6461ea32d28eb6647f2b658` |
| Address list | `0001:0097c1fc` |
| RVA | `0x97D1FC` (`0x14097D1FC` at the preferred base) |
| Size | 329 bytes, 86 instructions |

Signature, at the function's start + 0x0:

```
48 8B C4 48 89 58 08 48 89 70 10 48 89 78 18 55 41 56 41 57 48 8B EC 48 81 EC 80 00 00 00 48 8B DA
```

```asm
0097D1FC  48 8B C4                         mov     rax, rsp
0097D1FF  48 89 58 08                      mov     qword ptr [rax + 8], rbx
0097D203  48 89 70 10                      mov     qword ptr [rax + 0x10], rsi
0097D207  48 89 78 18                      mov     qword ptr [rax + 0x18], rdi
0097D20B  55                               push    rbp
0097D20C  41 56                            push    r14
0097D20E  41 57                            push    r15
0097D210  48 8B EC                         mov     rbp, rsp
0097D213  48 81 EC 80 00 00 00             sub     rsp, 0x80
0097D21A  48 8B DA                         mov     rbx, rdx
0097D21D  0F 29 70 D8                      movaps  xmmword ptr [rax - 0x28], xmm6
0097D221  48 8D 55 E0                      lea     rdx, [rbp - 0x20]
0097D225  0F 28 F3                         movaps  xmm6, xmm3
0097D228  49 8B F8                         mov     rdi, r8
0097D22B  4C 8B F1                         mov     r14, rcx
0097D22E  E8 C5 12 00 00                   call    0x97e4f8                                  ; hash 2679119876
0097D233  48 8B 4D E0                      mov     rcx, qword ptr [rbp - 0x20]
0097D237  48 85 C9                         test    rcx, rcx
0097D23A  0F 84 00 01 00 00                je      0x97d340
0097D240  48 8D 55 C0                      lea     rdx, [rbp - 0x40]
0097D244  E8 13 FE 9A FF                   call    0x32d05c                                  ; hash 1988300735
0097D249  48 39 18                         cmp     qword ptr [rax], rbx
0097D24C  0F 84 2E B9 B7 01                je      0x24f8b80
0097D252  49 8B CE                         mov     rcx, r14
0097D255  45 33 FF                         xor     r15d, r15d
0097D258  E8 0B FC 9A FF                   call    0x32ce68                                  ; hash 2214270382
0097D25D  85 C0                            test    eax, eax
0097D25F  0F 84 DB 00 00 00                je      0x97d340
0097D265  41 8D 77 01                      lea     esi, [r15 + 1]
0097D269  45 8B C7                         mov     r8d, r15d
0097D26C  48 8D 55 D0                      lea     rdx, [rbp - 0x30]
0097D270  49 8B CE                         mov     rcx, r14
0097D273  E8 30 FA 9A FF                   call    0x32cca8                                  ; hash 3215794229
0097D278  48 8B 4D D0                      mov     rcx, qword ptr [rbp - 0x30]
0097D27C  48 85 C9                         test    rcx, rcx
0097D27F  0F 84 B6 00 00 00                je      0x97d33b
0097D285  48 8D 55 C0                      lea     rdx, [rbp - 0x40]
0097D289  E8 CE FD 9A FF                   call    0x32d05c                                  ; hash 1988300735
0097D28E  48 39 5D C0                      cmp     qword ptr [rbp - 0x40], rbx
0097D292  0F 85 FA B8 B7 01                jne     0x24f8b92
0097D298  8B 45 48                         mov     eax, dword ptr [rbp + 0x48]
0097D29B  0F 28 DE                         movaps  xmm3, xmm6
0097D29E  40 88 74 24 30                   mov     byte ptr [rsp + 0x30], sil
0097D2A3  4C 8B C7                         mov     r8, rdi
0097D2A6  89 44 24 28                      mov     dword ptr [rsp + 0x28], eax
0097D2AA  41 8B D7                         mov     edx, r15d
0097D2AD  83 64 24 20 00                   and     dword ptr [rsp + 0x20], 0
0097D2B2  49 8B CE                         mov     rcx, r14
0097D2B5  E8 B6 A9 7A 01                   call    0x2127c70                                 ; hash 2987664085
0097D2BA  48 8B 05 77 28 24 03             mov     rax, qword ptr [rip + 0x3242877]          ; .data 0x3bbfb38, hash 2549221846
0097D2C1  48 8B B8 C8 00 00 00             mov     rdi, qword ptr [rax + 0xc8]
0097D2C8  48 85 FF                         test    rdi, rdi
0097D2CB  74 37                            je      0x97d304
0097D2CD  48 8D 4D C0                      lea     rcx, [rbp - 0x40]
0097D2D1  E8 92 01 00 00                   call    0x97d468                                  ; hash 3460174995
0097D2D6  48 8B 10                         mov     rdx, qword ptr [rax]
0097D2D9  E8 0A 02 00 00                   call    0x97d4e8                                  ; hash 625092727
0097D2DE  48 85 C0                         test    rax, rax
0097D2E1  74 21                            je      0x97d304
0097D2E3  48 8B BF 00 01 00 00             mov     rdi, qword ptr [rdi + 0x100]
0097D2EA  48 8D 55 C8                      lea     rdx, [rbp - 0x38]
0097D2EE  4C 8B C3                         mov     r8, rbx
0097D2F1  48 8B C8                         mov     rcx, rax
0097D2F4  E8 B7 01 00 00                   call    0x97d4b0                                  ; hash 687478601, 113776296
0097D2F9  48 8B CF                         mov     rcx, rdi
0097D2FC  48 8B 10                         mov     rdx, qword ptr [rax]
0097D2FF  E8 54 7A 0E 00                   call    0xa64d58                                  ; hash 2418348128
0097D304  48 8D 4D D0                      lea     rcx, [rbp - 0x30]
0097D308  E8 8B 84 81 FF                   call    0x195798                                  ; hash 2867927433, 56828197, 4118420985, ...
0097D30D  48 8D 4D E0                      lea     rcx, [rbp - 0x20]
0097D311  E8 82 84 81 FF                   call    0x195798                                  ; hash 2867927433, 56828197, 4118420985, ...
0097D316  0F 28 74 24 70                   movaps  xmm6, xmmword ptr [rsp + 0x70]
0097D31B  4C 8D 9C 24 80 00 00 00          lea     r11, [rsp + 0x80]
0097D323  49 8B 5B 20                      mov     rbx, qword ptr [r11 + 0x20]
0097D327  40 8A C6                         mov     al, sil
0097D32A  49 8B 73 28                      mov     rsi, qword ptr [r11 + 0x28]
0097D32E  49 8B 7B 30                      mov     rdi, qword ptr [r11 + 0x30]
0097D332  49 8B E3                         mov     rsp, r11
0097D335  41 5F                            pop     r15
0097D337  41 5E                            pop     r14
0097D339  5D                               pop     rbp
0097D33A  C3                               ret
0097D33B  40 32 F6                         xor     sil, sil
0097D33E  EB C4                            jmp     0x97d304
0097D340  40 32 F6                         xor     sil, sil
0097D343  EB C8                            jmp     0x97d30d
```

### kWeatherTickHash

`void Tick(system, float timeOfDayInHours)`: runs the weather cycle on every frame. Hooked.

| | |
|---|---|
| Source | `native\src\World.cpp:118` |
| Hash | 3840414342 |
| Secondary hash | `f0db75205ab6e8db1bc921119577dfce3a3bbcd0fbd129fccc6faf6a9ae9d6b9` |
| Address list | `0001:0051e2b0` |
| RVA | `0x51F2B0` (`0x14051F2B0` at the preferred base) |
| Size | 416 bytes, 104 instructions |

Signature, at the function's start + 0x0:

```
48 8B C4 53 48 83 EC 70 80 B9 ?? ?? ?? ?? 00 48 8B D9 0F 29 70 E8
```

```asm
0051F2B0  48 8B C4                         mov     rax, rsp
0051F2B3  53                               push    rbx
0051F2B4  48 83 EC 70                      sub     rsp, 0x70
0051F2B8  80 B9 8C 00 00 00 00             cmp     byte ptr [rcx + 0x8c], 0
0051F2BF  48 8B D9                         mov     rbx, rcx
0051F2C2  0F 29 70 E8                      movaps  xmmword ptr [rax - 0x18], xmm6
0051F2C6  0F 29 78 D8                      movaps  xmmword ptr [rax - 0x28], xmm7
0051F2CA  44 0F 29 40 C8                   movaps  xmmword ptr [rax - 0x38], xmm8
0051F2CF  44 0F 29 48 B8                   movaps  xmmword ptr [rax - 0x48], xmm9
0051F2D4  44 0F 29 50 A8                   movaps  xmmword ptr [rax - 0x58], xmm10
0051F2D9  44 0F 28 D1                      movaps  xmm10, xmm1
0051F2DD  0F 84 3F 01 00 00                je      0x51f422
0051F2E3  E8 80 DB E0 FF                   call    0x32ce68                                  ; hash 2214270382
0051F2E8  85 C0                            test    eax, eax
0051F2EA  0F 84 32 01 00 00                je      0x51f422
0051F2F0  48 8B CB                         mov     rcx, rbx
0051F2F3  E8 A8 88 C0 01                   call    0x2127ba0                                 ; hash 3493204539
0051F2F8  41 0F 28 F2                      movaps  xmm6, xmm10
0051F2FC  F3 0F 5C F0                      subss   xmm6, xmm0
0051F300  0F 28 C6                         movaps  xmm0, xmm6
0051F303  E8 C4 B8 46 01                   call    0x198abcc                                 ; hash 188416731
0051F308  85 C0                            test    eax, eax
0051F30A  74 0A                            je      0x51f316
0051F30C  F3 0F 10 05 78 B3 29 03          movss   xmm0, dword ptr [rip + 0x329b378]         ; .rdata 0x37ba68c, hash 697042058
0051F314  EB 08                            jmp     0x51f31e
0051F316  F3 0F 10 05 02 AE 29 03          movss   xmm0, dword ptr [rip + 0x329ae02]         ; .rdata 0x37ba120, hash 672400475
0051F31E  F3 44 0F 10 05 99 D1 29 03       movss   xmm8, dword ptr [rip + 0x329d199]         ; .rdata 0x37bc4c0, hash 372969045
0051F327  0F 28 D6                         movaps  xmm2, xmm6
0051F32A  F3 0F 5C D0                      subss   xmm2, xmm0
0051F32E  0F 28 CE                         movaps  xmm1, xmm6
0051F331  41 0F 54 C8                      andps   xmm1, xmm8
0051F335  0F 28 C2                         movaps  xmm0, xmm2
0051F338  41 0F 54 C0                      andps   xmm0, xmm8
0051F33C  0F 2F C8                         comiss  xmm1, xmm0
0051F33F  72 03                            jb      0x51f344
0051F341  0F 28 F2                         movaps  xmm6, xmm2
0051F344  45 0F 57 C9                      xorps   xmm9, xmm9
0051F348  41 0F 2F F1                      comiss  xmm6, xmm9
0051F34C  76 6F                            jbe     0x51f3bd
0051F34E  F3 0F 10 BB A8 00 00 00          movss   xmm7, dword ptr [rbx + 0xa8]
0051F356  0F 28 C6                         movaps  xmm0, xmm6
0051F359  F3 0F 5C 7B 70                   subss   xmm7, dword ptr [rbx + 0x70]
0051F35E  41 0F 54 C0                      andps   xmm0, xmm8
0051F362  F3 41 0F 5F F9                   maxss   xmm7, xmm9
0051F367  0F 2F C7                         comiss  xmm0, xmm7
0051F36A  0F 86 A8 00 00 00                jbe     0x51f418
0051F370  41 0F 2F F9                      comiss  xmm7, xmm9
0051F374  76 43                            jbe     0x51f3b9
0051F376  48 8B CB                         mov     rcx, rbx
0051F379  E8 22 88 C0 01                   call    0x2127ba0                                 ; hash 3493204539
0051F37E  48 8B 4B 60                      mov     rcx, qword ptr [rbx + 0x60]
0051F382  F3 0F 58 C7                      addss   xmm0, xmm7
0051F386  0F 28 C8                         movaps  xmm1, xmm0
0051F389  E8 3A FE FF FF                   call    0x51f1c8                                  ; kKeepTimeHash
0051F38E  8B 93 80 00 00 00                mov     edx, dword ptr [rbx + 0x80]
0051F394  F3 0F 5C F7                      subss   xmm6, xmm7
0051F398  FF C2                            inc     edx
0051F39A  48 8B CB                         mov     rcx, rbx
0051F39D  E8 C2 EC 45 00                   call    0x97e064                                  ; hash 1428100262
0051F3A2  48 8B CB                         mov     rcx, rbx
0051F3A5  E8 B2 EB 45 00                   call    0x97df5c                                  ; hash 1488196846
0051F3AA  0F 28 CE                         movaps  xmm1, xmm6
0051F3AD  0F 28 F8                         movaps  xmm7, xmm0
0051F3B0  41 0F 54 C8                      andps   xmm1, xmm8
0051F3B4  0F 2F C8                         comiss  xmm1, xmm0
0051F3B7  77 B7                            ja      0x51f370
0051F3B9  41 0F 2F F1                      comiss  xmm6, xmm9
0051F3BD  73 59                            jae     0x51f418
0051F3BF  F3 0F 10 7B 70                   movss   xmm7, dword ptr [rbx + 0x70]
0051F3C4  0F 28 C6                         movaps  xmm0, xmm6
0051F3C7  41 0F 54 C0                      andps   xmm0, xmm8
0051F3CB  0F 2F C7                         comiss  xmm0, xmm7
0051F3CE  76 48                            jbe     0x51f418
0051F3D0  48 8B CB                         mov     rcx, rbx
0051F3D3  E8 C8 87 C0 01                   call    0x2127ba0                                 ; hash 3493204539
0051F3D8  48 8B 4B 60                      mov     rcx, qword ptr [rbx + 0x60]
0051F3DC  F3 0F 5C C7                      subss   xmm0, xmm7
0051F3E0  0F 28 C8                         movaps  xmm1, xmm0
0051F3E3  E8 E0 FD FF FF                   call    0x51f1c8                                  ; kKeepTimeHash
0051F3E8  8B 93 80 00 00 00                mov     edx, dword ptr [rbx + 0x80]
0051F3EE  F3 0F 58 F7                      addss   xmm6, xmm7
0051F3F2  FF CA                            dec     edx
0051F3F4  48 8B CB                         mov     rcx, rbx
0051F3F7  E8 68 EC 45 00                   call    0x97e064                                  ; hash 1428100262
0051F3FC  48 8B CB                         mov     rcx, rbx
0051F3FF  E8 58 EB 45 00                   call    0x97df5c                                  ; hash 1488196846
0051F404  0F 28 CE                         movaps  xmm1, xmm6
0051F407  F3 0F 11 43 70                   movss   dword ptr [rbx + 0x70], xmm0
0051F40C  41 0F 54 C8                      andps   xmm1, xmm8
0051F410  0F 28 F8                         movaps  xmm7, xmm0
0051F413  0F 2F C8                         comiss  xmm1, xmm0
0051F416  77 B8                            ja      0x51f3d0
0051F418  F3 0F 58 73 70                   addss   xmm6, dword ptr [rbx + 0x70]
0051F41D  F3 0F 11 73 70                   movss   dword ptr [rbx + 0x70], xmm6
0051F422  48 8B 4B 60                      mov     rcx, qword ptr [rbx + 0x60]
0051F426  41 0F 28 CA                      movaps  xmm1, xmm10
0051F42A  0F 28 74 24 60                   movaps  xmm6, xmmword ptr [rsp + 0x60]
0051F42F  0F 28 7C 24 50                   movaps  xmm7, xmmword ptr [rsp + 0x50]
0051F434  44 0F 28 44 24 40                movaps  xmm8, xmmword ptr [rsp + 0x40]
0051F43A  44 0F 28 4C 24 30                movaps  xmm9, xmmword ptr [rsp + 0x30]
0051F440  44 0F 28 54 24 20                movaps  xmm10, xmmword ptr [rsp + 0x20]
0051F446  48 83 C4 70                      add     rsp, 0x70
0051F44A  5B                               pop     rbx
0051F44B  E9 78 FD FF FF                   jmp     0x51f1c8                                  ; kKeepTimeHash
```

### kKeepTimeHash

Passes the time of day on to the environment system: what the weather tick does when the cycle is switched off.

| | |
|---|---|
| Source | `native\src\World.cpp:119` |
| Hash | 989664331 |
| Secondary hash | `b4ec02926e71c5cf274a3f0a324a7d7993171e8adad21d6524679ad1934f56cc` |
| Address list | `0001:0051e1c8` |
| RVA | `0x51F1C8` (`0x14051F1C8` at the preferred base) |
| Size | 232 bytes, 51 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 83 EC 40 0F 29 74 24 30 48 8B D9 0F 28 F1
```

```asm
0051F1C8  40 53                            push    rbx
0051F1CA  48 83 EC 40                      sub     rsp, 0x40
0051F1CE  0F 29 74 24 30                   movaps  xmmword ptr [rsp + 0x30], xmm6
0051F1D3  48 8B D9                         mov     rbx, rcx
0051F1D6  0F 28 F1                         movaps  xmm6, xmm1
0051F1D9  44 0F 29 44 24 20                movaps  xmmword ptr [rsp + 0x20], xmm8
0051F1DF  F3 0F 5C B1 40 01 00 00          subss   xmm6, dword ptr [rcx + 0x140]
0051F1E7  44 0F 28 C1                      movaps  xmm8, xmm1
0051F1EB  0F 28 C6                         movaps  xmm0, xmm6
0051F1EE  E8 D9 B9 46 01                   call    0x198abcc                                 ; hash 188416731
0051F1F3  F3 0F 10 2D 25 AF 29 03          movss   xmm5, dword ptr [rip + 0x329af25]         ; .rdata 0x37ba120, hash 672400475
0051F1FB  85 C0                            test    eax, eax
0051F1FD  0F 85 A0 00 00 00                jne     0x51f2a3
0051F203  0F 28 C5                         movaps  xmm0, xmm5
0051F206  0F 28 D6                         movaps  xmm2, xmm6
0051F209  0F 28 CE                         movaps  xmm1, xmm6
0051F20C  0F 54 0D AD D2 29 03             andps   xmm1, xmmword ptr [rip + 0x329d2ad]       ; .rdata 0x37bc4c0, hash 372969045
0051F213  F3 0F 5C D0                      subss   xmm2, xmm0
0051F217  0F 28 C2                         movaps  xmm0, xmm2
0051F21A  0F 54 05 9F D2 29 03             andps   xmm0, xmmword ptr [rip + 0x329d29f]       ; .rdata 0x37bc4c0, hash 372969045
0051F221  0F 2F C8                         comiss  xmm1, xmm0
0051F224  73 78                            jae     0x51f29e
0051F226  48 8D 4B 48                      lea     rcx, [rbx + 0x48]
0051F22A  41 B8 01 00 00 00                mov     r8d, 1
0051F230  0F 28 CE                         movaps  xmm1, xmm6
0051F233  E8 54 F7 FF FF                   call    0x51e98c                                  ; hash 1775641246
0051F238  0F 28 CD                         movaps  xmm1, xmm5
0051F23B  41 0F 28 C0                      movaps  xmm0, xmm8
0051F23F  E8 C4 87 AD 01                   call    0x1ff7a08                                 ; hash 103940621
0051F244  0F 28 C8                         movaps  xmm1, xmm0
0051F247  F3 0F 11 83 40 01 00 00          movss   dword ptr [rbx + 0x140], xmm0
0051F24F  F3 0F 5C 8B 44 01 00 00          subss   xmm1, dword ptr [rbx + 0x144]
0051F257  0F 54 0D 62 D2 29 03             andps   xmm1, xmmword ptr [rip + 0x329d262]       ; .rdata 0x37bc4c0, hash 372969045
0051F25E  0F 2F 0D 67 A8 29 03             comiss  xmm1, dword ptr [rip + 0x329a867]         ; .rdata 0x37b9acc, hash 678823011
0051F265  77 1D                            ja      0x51f284
0051F267  44 0F 28 44 24 20                movaps  xmm8, xmmword ptr [rsp + 0x20]
0051F26D  F3 0F 5C C6                      subss   xmm0, xmm6
0051F271  0F 28 74 24 30                   movaps  xmm6, xmmword ptr [rsp + 0x30]
0051F276  F3 0F 11 83 44 01 00 00          movss   dword ptr [rbx + 0x144], xmm0
0051F27E  48 83 C4 40                      add     rsp, 0x40
0051F282  5B                               pop     rbx
0051F283  C3                               ret
0051F284  48 8B 0D 5D D8 69 03             mov     rcx, qword ptr [rip + 0x369d85d]          ; .data 0x3bbcae8, hash 1931610229
0051F28B  48 8B 01                         mov     rax, qword ptr [rcx]
0051F28E  FF 90 F8 00 00 00                call    qword ptr [rax + 0xf8]
0051F294  F3 0F 10 83 40 01 00 00          movss   xmm0, dword ptr [rbx + 0x140]
0051F29C  EB C9                            jmp     0x51f267
0051F29E  0F 28 F2                         movaps  xmm6, xmm2
0051F2A1  EB 83                            jmp     0x51f226
0051F2A3  F3 0F 10 05 E1 B3 29 03          movss   xmm0, dword ptr [rip + 0x329b3e1]         ; .rdata 0x37ba68c, hash 697042058
0051F2AB  E9 56 FF FF FF                   jmp     0x51f206
```

### kTimeUpdateHash

`void Update(system, float delta, context)`: the per-frame update of gameTimeSystem. Hooked.

| | |
|---|---|
| Source | `native\src\World.cpp:120` |
| Hash | 4103279179 |
| Secondary hash | `afe50261c39460954b1dad13f5647b4c44cda02a50673538dafc2df3d78a9931` |
| Address list | `0001:007bfca0` |
| RVA | `0x7C0CA0` (`0x1407C0CA0` at the preferred base) |
| Size | 1102 bytes, 282 instructions |

Signature, at the function's start + 0x0:

```
48 8B C4 55 53 56 57 41 54 41 56 41 57 48 8D 68 A1 48 81 EC C0 00 00 00 0F 29 70 B8
```

```asm
007C0CA0  48 8B C4                         mov     rax, rsp
007C0CA3  55                               push    rbp
007C0CA4  53                               push    rbx
007C0CA5  56                               push    rsi
007C0CA6  57                               push    rdi
007C0CA7  41 54                            push    r12
007C0CA9  41 56                            push    r14
007C0CAB  41 57                            push    r15
007C0CAD  48 8D 68 A1                      lea     rbp, [rax - 0x5f]
007C0CB1  48 81 EC C0 00 00 00             sub     rsp, 0xc0
007C0CB8  0F 29 70 B8                      movaps  xmmword ptr [rax - 0x48], xmm6
007C0CBC  4C 8B F1                         mov     r14, rcx
007C0CBF  0F 28 F1                         movaps  xmm6, xmm1
007C0CC2  48 83 C1 60                      add     rcx, 0x60
007C0CC6  F3 41 0F 10 08                   movss   xmm1, dword ptr [r8]
007C0CCB  49 8B D8                         mov     rbx, r8
007C0CCE  E8 1D 04 00 00                   call    0x7c10f0                                  ; hash 972426895
007C0CD3  49 8D 4E 78                      lea     rcx, [r14 + 0x78]
007C0CD7  0F 28 CE                         movaps  xmm1, xmm6
007C0CDA  E8 11 04 00 00                   call    0x7c10f0                                  ; hash 972426895
007C0CDF  F3 0F 10 0B                      movss   xmm1, dword ptr [rbx]
007C0CE3  49 8D 8E 88 00 00 00             lea     rcx, [r14 + 0x88]
007C0CEA  E8 01 04 00 00                   call    0x7c10f0                                  ; hash 972426895
007C0CEF  33 DB                            xor     ebx, ebx
007C0CF1  44 8D 63 01                      lea     r12d, [rbx + 1]
007C0CF5  EB 30                            jmp     0x7c0d27
007C0CF7  0F 57 C0                         xorps   xmm0, xmm0
007C0CFA  48 8D 55 97                      lea     rdx, [rbp - 0x69]
007C0CFE  49 8D 8E 40 31 03 00             lea     rcx, [r14 + 0x33140]
007C0D05  F3 0F 7F 45 97                   movdqu  xmmword ptr [rbp - 0x69], xmm0
007C0D0A  E8 A5 48 9D FF                   call    0x1955b4                                  ; hash 622931800
007C0D0F  45 8B C4                         mov     r8d, r12d
007C0D12  48 8D 55 97                      lea     rdx, [rbp - 0x69]
007C0D16  49 8B CE                         mov     rcx, r14
007C0D19  E8 16 85 3B 00                   call    0xb79234                                  ; hash 2682788900
007C0D1E  48 8D 4D 97                      lea     rcx, [rbp - 0x69]
007C0D22  E8 71 4A 9D FF                   call    0x195798                                  ; hash 2867927433, 56828197, 4118420985, ...
007C0D27  41 8B 86 C0 31 06 00             mov     eax, dword ptr [r14 + 0x631c0]
007C0D2E  85 C0                            test    eax, eax
007C0D30  75 C5                            jne     0x7c0cf7
007C0D32  EB 30                            jmp     0x7c0d64
007C0D34  0F 57 C0                         xorps   xmm0, xmm0
007C0D37  48 8D 55 A7                      lea     rdx, [rbp - 0x59]
007C0D3B  49 8D 8E C0 BA 06 00             lea     rcx, [r14 + 0x6bac0]
007C0D42  F3 0F 7F 45 A7                   movdqu  xmmword ptr [rbp - 0x59], xmm0
007C0D47  E8 A4 8C 9B 01                   call    0x21799f0                                 ; hash 4180684567
007C0D4C  45 33 C0                         xor     r8d, r8d
007C0D4F  48 8D 55 A7                      lea     rdx, [rbp - 0x59]
007C0D53  49 8B CE                         mov     rcx, r14
007C0D56  E8 D9 84 3B 00                   call    0xb79234                                  ; hash 2682788900
007C0D5B  48 8D 4D A7                      lea     rcx, [rbp - 0x59]
007C0D5F  E8 2C 4A 9D FF                   call    0x195790                                  ; hash 80416077, 670639883, 1267732156, ...
007C0D64  41 8B 86 40 EB 06 00             mov     eax, dword ptr [r14 + 0x6eb40]
007C0D6B  85 C0                            test    eax, eax
007C0D6D  75 C5                            jne     0x7c0d34
007C0D6F  EB 1B                            jmp     0x7c0d8c
007C0D71  48 8D 55 67                      lea     rdx, [rbp + 0x67]
007C0D75  49 8D 8E 00 32 06 00             lea     rcx, [r14 + 0x63200]
007C0D7C  E8 5F 8B 9B 01                   call    0x21798e0                                 ; hash 1036330016
007C0D81  8B 55 67                         mov     edx, dword ptr [rbp + 0x67]
007C0D84  49 8B CE                         mov     rcx, r14
007C0D87  E8 A4 83 3B 00                   call    0xb79130                                  ; hash 382209440
007C0D8C  41 8B 86 48 BA 06 00             mov     eax, dword ptr [r14 + 0x6ba48]
007C0D93  85 C0                            test    eax, eax
007C0D95  75 DA                            jne     0x7c0d71
007C0D97  41 8B BE 8C EB 06 00             mov     edi, dword ptr [r14 + 0x6eb8c]
007C0D9E  41 2B FC                         sub     edi, r12d
007C0DA1  78 48                            js      0x7c0deb
007C0DA3  49 8D B6 80 EB 06 00             lea     rsi, [r14 + 0x6eb80]
007C0DAA  8B D7                            mov     edx, edi
007C0DAC  48 8B CE                         mov     rcx, rsi
007C0DAF  E8 9C 71 9C FF                   call    0x187f50                                  ; hash 2438157136, 3146910364, 467868410, ...
007C0DB4  49 8B D6                         mov     rdx, r14
007C0DB7  48 8B 08                         mov     rcx, qword ptr [rax]
007C0DBA  48 8B 01                         mov     rax, qword ptr [rcx]
007C0DBD  FF 50 18                         call    qword ptr [rax + 0x18]
007C0DC0  8B D7                            mov     edx, edi
007C0DC2  48 8B CE                         mov     rcx, rsi
007C0DC5  E8 86 71 9C FF                   call    0x187f50                                  ; hash 2438157136, 3146910364, 467868410, ...
007C0DCA  48 8B 08                         mov     rcx, qword ptr [rax]
007C0DCD  48 8B 01                         mov     rax, qword ptr [rcx]
007C0DD0  FF 50 10                         call    qword ptr [rax + 0x10]
007C0DD3  84 C0                            test    al, al
007C0DD5  74 0F                            je      0x7c0de6
007C0DD7  44 8B C7                         mov     r8d, edi
007C0DDA  48 8D 55 FF                      lea     rdx, [rbp - 1]
007C0DDE  48 8B CE                         mov     rcx, rsi
007C0DE1  E8 4A 84 2E 02                   call    0x2aa9230                                 ; hash 995123522
007C0DE6  41 2B FC                         sub     edi, r12d
007C0DE9  79 BF                            jns     0x7c0daa
007C0DEB  49 8B 8E E8 00 00 00             mov     rcx, qword ptr [r14 + 0xe8]
007C0DF2  48 8B 01                         mov     rax, qword ptr [rcx]
007C0DF5  FF 90 D8 00 00 00                call    qword ptr [rax + 0xd8]
007C0DFB  84 C0                            test    al, al
007C0DFD  0F 85 87 00 00 00                jne     0x7c0e8a
007C0E03  49 8B CE                         mov     rcx, r14
007C0E06  49 8D 76 70                      lea     rsi, [r14 + 0x70]
007C0E0A  E8 81 CB 5E 00                   call    0xdad990                                  ; hash 3091009938
007C0E0F  F3 41 0F 59 B6 90 EB 06 00       mulss   xmm6, dword ptr [r14 + 0x6eb90]
007C0E18  48 8B CE                         mov     rcx, rsi
007C0E1B  F3 0F 59 C6                      mulss   xmm0, xmm6
007C0E1F  0F 28 C8                         movaps  xmm1, xmm0
007C0E22  E8 A5 0C 88 00                   call    0x1041acc                                 ; hash 417467834
007C0E27  48 8B CE                         mov     rcx, rsi
007C0E2A  E8 C5 E9 D5 FF                   call    0x51f7f4                                  ; hash 1588400015
007C0E2F  0F 2F 05 FA 8E FF 02             comiss  xmm0, dword ptr [rip + 0x2ff8efa]         ; .rdata 0x37b9d30, hash 679281764
007C0E36  72 52                            jb      0x7c0e8a
007C0E38  48 8B CE                         mov     rcx, rsi
007C0E3B  E8 B4 E9 D5 FF                   call    0x51f7f4                                  ; hash 1588400015
007C0E40  E8 13 C0 E6 01                   call    0x262ce58                                 ; hash 1129055866
007C0E45  49 8B 8E E8 00 00 00             mov     rcx, qword ptr [r14 + 0xe8]
007C0E4C  4C 8B C3                         mov     r8, rbx
007C0E4F  F3 48 0F 2C F8                   cvttss2si rdi, xmm0
007C0E54  48 8B 01                         mov     rax, qword ptr [rcx]
007C0E57  8B D7                            mov     edx, edi
007C0E59  FF 90 00 01 00 00                call    qword ptr [rax + 0x100]
007C0E5F  48 8B CE                         mov     rcx, rsi
007C0E62  E8 8D E9 D5 FF                   call    0x51f7f4                                  ; hash 1588400015
007C0E67  0F 57 C9                         xorps   xmm1, xmm1
007C0E6A  8B C7                            mov     eax, edi
007C0E6C  48 8B CE                         mov     rcx, rsi
007C0E6F  F3 48 0F 2A C8                   cvtsi2ss xmm1, rax
007C0E74  F3 0F 5C C1                      subss   xmm0, xmm1
007C0E78  0F 28 C8                         movaps  xmm1, xmm0
007C0E7B  E8 5C 43 9A 00                   call    0x11651dc                                 ; hash 1886064602
007C0E80  41 8B C4                         mov     eax, r12d
007C0E83  41 87 86 E0 00 00 00             xchg    dword ptr [r14 + 0xe0], eax
007C0E8A  48 8D 4D F7                      lea     rcx, [rbp - 9]
007C0E8E  E8 B5 02 00 00                   call    0x7c1148                                  ; hash 3499627682
007C0E93  49 8B CE                         mov     rcx, r14
007C0E96  48 8B 10                         mov     rdx, qword ptr [rax]
007C0E99  E8 B2 E5 D5 FF                   call    0x51f450                                  ; hash 2584678520
007C0E9E  41 8B C4                         mov     eax, r12d
007C0EA1  F0 41 0F B1 9E E0 00 00 00       lock cmpxchg dword ptr [r14 + 0xe0], ebx
007C0EAA  85 C0                            test    eax, eax
007C0EAC  0F 84 22 02 00 00                je      0x7c10d4
007C0EB2  41 8A F4                         mov     sil, r12b
007C0EB5  4D 8D BE 20 01 00 00             lea     r15, [r14 + 0x120]
007C0EBC  E9 F2 00 00 00                   jmp     0x7c0fb3
007C0EC1  40 84 F6                         test    sil, sil
007C0EC4  0F 84 F9 00 00 00                je      0x7c0fc3
007C0ECA  49 8B CF                         mov     rcx, r15
007C0ECD  E8 4E 25 8B 00                   call    0x1073420                                 ; hash 1670718914, 2226464259
007C0ED2  49 8B 8E E8 00 00 00             mov     rcx, qword ptr [r14 + 0xe8]
007C0ED9  48 8D 55 77                      lea     rdx, [rbp + 0x77]
007C0EDD  48 8B 30                         mov     rsi, qword ptr [rax]
007C0EE0  48 8B 06                         mov     rax, qword ptr [rsi]
007C0EE3  48 8B B8 20 01 00 00             mov     rdi, qword ptr [rax + 0x120]
007C0EEA  48 8B 01                         mov     rax, qword ptr [rcx]
007C0EED  FF 90 F8 00 00 00                call    qword ptr [rax + 0xf8]
007C0EF3  48 8B CE                         mov     rcx, rsi
007C0EF6  8B 10                            mov     edx, dword ptr [rax]
007C0EF8  FF D7                            call    rdi
007C0EFA  40 8A F0                         mov     sil, al
007C0EFD  41 3A C4                         cmp     al, r12b
007C0F00  75 0D                            jne     0x7c0f0f
007C0F02  49 8B CF                         mov     rcx, r15
007C0F05  E8 BE 31 9D FF                   call    0x1940c8                                  ; hash 3512867966
007C0F0A  E9 A4 00 00 00                   jmp     0x7c0fb3
007C0F0F  3C 02                            cmp     al, 2
007C0F11  0F 85 9C 00 00 00                jne     0x7c0fb3
007C0F17  45 39 A6 28 01 03 00             cmp     dword ptr [r14 + 0x30128], r12d
007C0F1E  0F 86 8F 00 00 00                jbe     0x7c0fb3
007C0F24  41 0F B7 07                      movzx   eax, word ptr [r15]
007C0F28  48 8D 4D B7                      lea     rcx, [rbp - 0x49]
007C0F2C  66 89 45 BF                      mov     word ptr [rbp - 0x41], ax
007C0F30  4C 89 7D B7                      mov     qword ptr [rbp - 0x49], r15
007C0F34  E8 57 85 3B 00                   call    0xb79490                                  ; hash 3061718636, 2586975787
007C0F39  48 8B C8                         mov     rcx, rax
007C0F3C  E8 2F 85 3B 00                   call    0xb79470                                  ; hash 179906375, 761079688
007C0F41  48 8D 55 7F                      lea     rdx, [rbp + 0x7f]
007C0F45  48 8B 08                         mov     rcx, qword ptr [rax]
007C0F48  48 8B 01                         mov     rax, qword ptr [rcx]
007C0F4B  FF 90 28 01 00 00                call    qword ptr [rax + 0x128]
007C0F51  49 8B CF                         mov     rcx, r15
007C0F54  48 8B F8                         mov     rdi, rax
007C0F57  E8 C4 24 8B 00                   call    0x1073420                                 ; hash 1670718914, 2226464259
007C0F5C  48 8B 08                         mov     rcx, qword ptr [rax]
007C0F5F  48 8B 11                         mov     rdx, qword ptr [rcx]
007C0F62  4C 8B 82 28 01 00 00             mov     r8, qword ptr [rdx + 0x128]
007C0F69  48 8D 55 87                      lea     rdx, [rbp - 0x79]
007C0F6D  41 FF D0                         call    r8
007C0F70  48 8B D0                         mov     rdx, rax
007C0F73  48 8B CF                         mov     rcx, rdi
007C0F76  E8 09 E4 B7 00                   call    0x133f384                                 ; hash 2011891778
007C0F7B  84 C0                            test    al, al
007C0F7D  74 34                            je      0x7c0fb3
007C0F7F  49 8B CF                         mov     rcx, r15
007C0F82  E8 99 24 8B 00                   call    0x1073420                                 ; hash 1670718914, 2226464259
007C0F87  48 8B D0                         mov     rdx, rax
007C0F8A  48 8D 4D C7                      lea     rcx, [rbp - 0x39]
007C0F8E  E8 7D 31 9D FF                   call    0x194110                                  ; hash 2312383911, 4241565749, 1031678560, ...
007C0F93  49 8B CF                         mov     rcx, r15
007C0F96  E8 2D 31 9D FF                   call    0x1940c8                                  ; hash 3512867966
007C0F9B  45 8B C4                         mov     r8d, r12d
007C0F9E  48 8D 55 C7                      lea     rdx, [rbp - 0x39]
007C0FA2  49 8B CE                         mov     rcx, r14
007C0FA5  E8 8A 82 3B 00                   call    0xb79234                                  ; hash 2682788900
007C0FAA  48 8D 4D C7                      lea     rcx, [rbp - 0x39]
007C0FAE  E8 DD 47 9D FF                   call    0x195790                                  ; hash 80416077, 670639883, 1267732156, ...
007C0FB3  49 8B CF                         mov     rcx, r15
007C0FB6  E8 C1 7B 2E 02                   call    0x2aa8b7c                                 ; hash 2367691691
007C0FBB  84 C0                            test    al, al
007C0FBD  0F 84 FE FE FF FF                je      0x7c0ec1
007C0FC3  41 8A F4                         mov     sil, r12b
007C0FC6  4D 8D BE 30 01 03 00             lea     r15, [r14 + 0x30130]
007C0FCD  E9 F2 00 00 00                   jmp     0x7c10c4
007C0FD2  40 84 F6                         test    sil, sil
007C0FD5  0F 84 F9 00 00 00                je      0x7c10d4
007C0FDB  49 8B CF                         mov     rcx, r15
007C0FDE  E8 3D 24 8B 00                   call    0x1073420                                 ; hash 1670718914, 2226464259
007C0FE3  49 8B 8E E8 00 00 00             mov     rcx, qword ptr [r14 + 0xe8]
007C0FEA  48 8D 55 8B                      lea     rdx, [rbp - 0x75]
007C0FEE  48 8B 30                         mov     rsi, qword ptr [rax]
007C0FF1  48 8B 06                         mov     rax, qword ptr [rsi]
007C0FF4  48 8B B8 20 01 00 00             mov     rdi, qword ptr [rax + 0x120]
007C0FFB  48 8B 01                         mov     rax, qword ptr [rcx]
007C0FFE  FF 90 F8 00 00 00                call    qword ptr [rax + 0xf8]
007C1004  48 8B CE                         mov     rcx, rsi
007C1007  8B 10                            mov     edx, dword ptr [rax]
007C1009  FF D7                            call    rdi
007C100B  40 8A F0                         mov     sil, al
007C100E  41 3A C4                         cmp     al, r12b
007C1011  75 0D                            jne     0x7c1020
007C1013  49 8B CF                         mov     rcx, r15
007C1016  E8 E5 8A 9B 01                   call    0x2179b00                                 ; hash 3073580093
007C101B  E9 A4 00 00 00                   jmp     0x7c10c4
007C1020  3C 02                            cmp     al, 2
007C1022  0F 85 9C 00 00 00                jne     0x7c10c4
007C1028  45 39 A6 38 31 03 00             cmp     dword ptr [r14 + 0x33138], r12d
007C102F  0F 86 8F 00 00 00                jbe     0x7c10c4
007C1035  41 0F B7 07                      movzx   eax, word ptr [r15]
007C1039  48 8D 4D D7                      lea     rcx, [rbp - 0x29]
007C103D  66 89 45 DF                      mov     word ptr [rbp - 0x21], ax
007C1041  4C 89 7D D7                      mov     qword ptr [rbp - 0x29], r15
007C1045  E8 46 84 3B 00                   call    0xb79490                                  ; hash 3061718636, 2586975787
007C104A  48 8B C8                         mov     rcx, rax
007C104D  E8 1E 84 3B 00                   call    0xb79470                                  ; hash 179906375, 761079688
007C1052  48 8D 55 8F                      lea     rdx, [rbp - 0x71]
007C1056  48 8B 08                         mov     rcx, qword ptr [rax]
007C1059  48 8B 01                         mov     rax, qword ptr [rcx]
007C105C  FF 90 28 01 00 00                call    qword ptr [rax + 0x128]
007C1062  49 8B CF                         mov     rcx, r15
007C1065  48 8B F8                         mov     rdi, rax
007C1068  E8 B3 23 8B 00                   call    0x1073420                                 ; hash 1670718914, 2226464259
007C106D  48 8B 08                         mov     rcx, qword ptr [rax]
007C1070  48 8B 11                         mov     rdx, qword ptr [rcx]
007C1073  4C 8B 82 28 01 00 00             mov     r8, qword ptr [rdx + 0x128]
007C107A  48 8D 55 93                      lea     rdx, [rbp - 0x6d]
007C107E  41 FF D0                         call    r8
007C1081  48 8B D0                         mov     rdx, rax
007C1084  48 8B CF                         mov     rcx, rdi
007C1087  E8 F8 E2 B7 00                   call    0x133f384                                 ; hash 2011891778
007C108C  84 C0                            test    al, al
007C108E  74 34                            je      0x7c10c4
007C1090  49 8B CF                         mov     rcx, r15
007C1093  E8 88 23 8B 00                   call    0x1073420                                 ; hash 1670718914, 2226464259
007C1098  48 8B D0                         mov     rdx, rax
007C109B  48 8D 4D E7                      lea     rcx, [rbp - 0x19]
007C109F  E8 6C 30 9D FF                   call    0x194110                                  ; hash 2312383911, 4241565749, 1031678560, ...
007C10A4  49 8B CF                         mov     rcx, r15
007C10A7  E8 54 8A 9B 01                   call    0x2179b00                                 ; hash 3073580093
007C10AC  45 33 C0                         xor     r8d, r8d
007C10AF  48 8D 55 E7                      lea     rdx, [rbp - 0x19]
007C10B3  49 8B CE                         mov     rcx, r14
007C10B6  E8 79 81 3B 00                   call    0xb79234                                  ; hash 2682788900
007C10BB  48 8D 4D E7                      lea     rcx, [rbp - 0x19]
007C10BF  E8 CC 46 9D FF                   call    0x195790                                  ; hash 80416077, 670639883, 1267732156, ...
007C10C4  49 8B CF                         mov     rcx, r15
007C10C7  E8 24 86 9B 01                   call    0x21796f0                                 ; hash 1943608170
007C10CC  84 C0                            test    al, al
007C10CE  0F 84 FE FE FF FF                je      0x7c0fd2
007C10D4  0F 28 B4 24 B0 00 00 00          movaps  xmm6, xmmword ptr [rsp + 0xb0]
007C10DC  48 81 C4 C0 00 00 00             add     rsp, 0xc0
007C10E3  41 5F                            pop     r15
007C10E5  41 5E                            pop     r14
007C10E7  41 5C                            pop     r12
007C10E9  5F                               pop     rdi
007C10EA  5E                               pop     rsi
007C10EB  5B                               pop     rbx
007C10EC  5D                               pop     rbp
007C10ED  C3                               ret
```

### kFillEnvironmentHash

`void Fill(environment, context)`: fills the environment context of the frame, the blended area parameters among it. Hooked.

| | |
|---|---|
| Source | `native\src\World.cpp:121` |
| Hash | 4266402138 |
| Secondary hash | `39cac961245aca53a9f5cafc43d7b4f42f1f105fe7f4bad258d0b3ee6dab895c` |
| Address list | `0001:00490328` |
| RVA | `0x491328` (`0x140491328` at the preferred base) |
| Size | 146 bytes, 30 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 08 57 48 83 EC 20 F3 0F 10 91 ?? ?? ?? ?? 48 8B FA 48 8D 91
```

```asm
00491328  48 89 5C 24 08                   mov     qword ptr [rsp + 8], rbx
0049132D  57                               push    rdi
0049132E  48 83 EC 20                      sub     rsp, 0x20
00491332  F3 0F 10 91 40 01 00 00          movss   xmm2, dword ptr [rcx + 0x140]
0049133A  48 8B FA                         mov     rdi, rdx
0049133D  48 8D 91 20 01 00 00             lea     rdx, [rcx + 0x120]
00491344  48 8B D9                         mov     rbx, rcx
00491347  48 8B CF                         mov     rcx, rdi
0049134A  E8 A1 F1 FF FF                   call    0x4904f0                                  ; hash 3859621386
0049134F  8B 83 44 01 00 00                mov     eax, dword ptr [rbx + 0x144]
00491355  48 8B CB                         mov     rcx, rbx
00491358  89 87 CC 01 00 00                mov     dword ptr [rdi + 0x1cc], eax
0049135E  8B 83 48 01 00 00                mov     eax, dword ptr [rbx + 0x148]
00491364  89 87 D0 01 00 00                mov     dword ptr [rdi + 0x1d0], eax
0049136A  8B 83 4C 01 00 00                mov     eax, dword ptr [rbx + 0x14c]
00491370  89 87 D4 01 00 00                mov     dword ptr [rdi + 0x1d4], eax
00491376  E8 5D FF FF FF                   call    0x4912d8                                  ; hash 3327663716
0049137B  F3 0F 10 8F B8 01 00 00          movss   xmm1, dword ptr [rdi + 0x1b8]
00491383  48 8D 4B 48                      lea     rcx, [rbx + 0x48]
00491387  88 87 5F 0F 00 00                mov     byte ptr [rdi + 0xf5f], al
0049138D  41 B8 02 00 00 00                mov     r8d, 2
00491393  8B 83 58 01 00 00                mov     eax, dword ptr [rbx + 0x158]
00491399  89 87 34 03 00 00                mov     dword ptr [rdi + 0x334], eax
0049139F  E8 E8 D5 08 00                   call    0x51e98c                                  ; hash 1775641246
004913A4  48 8D 4B 48                      lea     rcx, [rbx + 0x48]
004913A8  48 8B D7                         mov     rdx, rdi
004913AB  48 8B 5C 24 30                   mov     rbx, qword ptr [rsp + 0x30]
004913B0  48 83 C4 20                      add     rsp, 0x20
004913B4  5F                               pop     rdi
004913B5  E9 7E 14 00 00                   jmp     0x492838                                  ; hash 2805998379
```

## Virtual tables

### kEnvironmentVtableHash

The virtual table of worldRuntimeSystemEnvironment.

| | |
|---|---|
| Source | `native\src\DebugView.cpp:38`, `native\src\World.cpp:115` |
| Hash | 705695411 |
| Secondary hash | `29133f1abb009db504c33161aaae8ee995cedb1033e07f2f75778c067d078f6c` |
| Address list | `0002:0009c868` |
| RVA | `0x308F868` (`0x14308F868` at the preferred base) |

Code refers to it in 2 places: `0x8BA175`, `0x8BA321`.

Signature of code which refers to the table, with the `lea` at signature + 0x0:

```
48 8D 05 ?? ?? ?? ?? 41 83 CF FF 48 89 01 48 8B D9 8B 81 ?? ?? ?? ?? 85 C0
```

The table is where that `lea` points: the address of the `lea` + 7 + the 32-bit number in its last four bytes. The code is in the function at `0x8BA15C`:

```asm
008BA175  48 8D 05 EC 56 7D 02             lea     rax, [rip + 0x27d56ec]                    ; .rdata 0x308f868, kEnvironmentVtableHash
008BA17C  41 83 CF FF                      or      r15d, 0xffffffff
008BA180  48 89 01                         mov     qword ptr [rcx], rax
008BA183  48 8B D9                         mov     rbx, rcx
008BA186  8B 81 C4 01 00 00                mov     eax, dword ptr [rcx + 0x1c4]
008BA18C  85 C0                            test    eax, eax
```

### kWeatherVtableHash

The virtual table of the weather system.

| | |
|---|---|
| Source | `native\src\World.cpp:114` |
| Hash | 112137041 |
| Secondary hash | `bbc5242ceba58ef31d758eecd43ddaa4c804af9af123dba599267ac7c5ff49cc` |
| Address list | `0002:0009c580` |
| RVA | `0x308F580` (`0x14308F580` at the preferred base) |

Code refers to it in 2 places: `0x8B8827`, `0x8B936A`.

Signature of code which refers to the table, with the `lea` at signature + 0x0:

```
48 8D 05 ?? ?? ?? ?? 33 ED 40 88 69 50 48 89 01 48 8D 05 ?? ?? ?? ?? 48 89 41 48
```

The table is where that `lea` points: the address of the `lea` + 7 + the 32-bit number in its last four bytes. The code is in the function at `0x8B8810`:

```asm
008B8827  48 8D 05 52 6D 7D 02             lea     rax, [rip + 0x27d6d52]                    ; .rdata 0x308f580, kWeatherVtableHash
008B882E  33 ED                            xor     ebp, ebp
008B8830  40 88 69 50                      mov     byte ptr [rcx + 0x50], bpl
008B8834  48 89 01                         mov     qword ptr [rcx], rax
008B8837  48 8D 05 32 6D 7D 02             lea     rax, [rip + 0x27d6d32]                    ; .rdata 0x308f570, hash 1895569757
008B883E  48 89 41 48                      mov     qword ptr [rcx + 0x48], rax
```

### kTimeSystemVtableHash

The virtual table of gameTimeSystem.

| | |
|---|---|
| Source | `native\src\World.cpp:116` |
| Hash | 1763051579 |
| Secondary hash | `db50d8bf00705b4729fa22b1ed94a6c63346e7706517745c8a1837f5e834725d` |
| Address list | `0002:000ca228` |
| RVA | `0x30BD228` (`0x1430BD228` at the preferred base) |

Code refers to it in 2 places: `0xB268FA`, `0xB2699A`.

Signature of code which refers to the table, with the `lea` at signature + 0x0:

```
48 8D 05 ?? ?? ?? ?? 48 8B D9 48 89 01 48 81 C1 80 EB 06 00
```

The table is where that `lea` points: the address of the `lea` + 7 + the 32-bit number in its last four bytes. The code is in the function at `0xB268F4`:

```asm
00B268FA  48 8D 05 27 69 59 02             lea     rax, [rip + 0x2596927]                    ; .rdata 0x30bd228, kTimeSystemVtableHash
00B26901  48 8B D9                         mov     rbx, rcx
00B26904  48 89 01                         mov     qword ptr [rcx], rax
00B26907  48 81 C1 80 EB 06 00             add     rcx, 0x6eb80
```
