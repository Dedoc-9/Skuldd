**A.4, a cost counter read between two runs of its clause, and after them (NV-4; REREAD-1's C8 before).**

Produced by `research/rust-core/gen_worked_10.py` from the reference: `src/orlog/interp.py` sha256
b229cfdfde466a023d8f001fd91c7cc49ddd67fefe54d8dd60d08601f322e102,
`src/orlog/sema.py` sha256
66ac2d35335634c1616a0b8a9176624a981ef2ebf18045e1da1662ec2f1ff373.

The text:
```
§1 Let n be 0.
§2 For each i from 1 to 2, do the following.
§2.1 While n < i, at most 5 times, do the following.
§2.1.1 Increase n by 1.
§2.2 We claim that true, by the certificate of §2.1.
§3 We claim that true, by the certificate of §2.1.
```
The law bytes:
```
orlog-law 0
(decimals fixed)
(clause 1 0 (let 0 "n" (lit int 0)))
(clause 2 0 (for 1 (lit int 1) (lit int 2)))
(clause 3 2 (while 5 (< bool (var 0) (var 1))))
(clause 4 3 (change + 0 - (lit int 1)))
(clause 5 2 (claim 0 (lit bool 1) (certificate 3) (given )))
(clause 6 0 (claim 1 (lit bool 1) (certificate 3) (given )))
```
TEXTSEAL `6583e959410110228fc726b30c280f9d360f8d1a51bc09d2aa8a132fae5a50ba`; the law seal `8069ac77f52fa57732ad24fc33c7fed8f97382f351798683fb518009a2b86a65`; the seal words `madon-pudul-zihoz-pijul`.

The reference's receipt (the core's differs in its backend line only):
```
orlog-receipt 0
backend reference
law-seal 8069ac77f52fa57732ad24fc33c7fed8f97382f351798683fb518009a2b86a65
text-seal 6583e959410110228fc726b30c280f9d360f8d1a51bc09d2aa8a132fae5a50ba
status COMPLETED
output-bytes 0
output-sha256 e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
events 8
trace-head f61c0982324906c6ed5f9e3df12962955578534c9c00437ac3bbb57a6e4c1250
ops 19
claims 2
claim 0 5 2 2 0 3 12
claim 1 6 1 1 0 3 12
end
```
Its trace (8 events):
```
1 A 1 00000000490000000000000000 f9506296dfbf1dc0cca864c04bb99a9487ae1240a39a4e02e9cd464ef11f3002
2 A 2 00000001490000000000000001 fecd0e53a2c9d00ea547862c3631aa5a09a404515bc43bfd6ee7c2daf012374c
3 A 4 00000000490000000000000001 49e19994bad36086d813b86bdc480315c47fb8ba7e4956fd62f1e2b3da33f91b
4 C 5 0000000001 04402818121d975623763cb29bb8e141d651cc752b2987ce97ecfc7b3c843683
5 A 2 00000001490000000000000002 a61e379c859f284f9c60d7e35f8811eac9389f612be5e82e03186c44ccdef2c6
6 A 4 00000000490000000000000002 8ad9567f7b4749cd64755a6db86162cdeafd5f6aebe19aa41fc67bfcb49d5bab
7 C 5 0000000001 5451d9ca0316209dc69a59068e2e1af1c28aeb45b7711681451bbfeff8df672f
8 C 6 0000000101 f61c0982324906c6ed5f9e3df12962955578534c9c00437ac3bbb57a6e4c1250
```
