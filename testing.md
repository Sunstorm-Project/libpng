# Libpng testing

The first Sunstorm package installed on Solaris 7 in an emulated
SPARCstation 4 with zlib 1.3.2. The stock Solaris shell smoke test
verified the installed library, headers, configuration script and
exported symbols. A separate client encoded and decoded an RGBA
pixel and verified that its channels were unchanged.

After installation, run the package test and compile the round-trip
client with native GCC.

```sh
sh recipes/libpng/test.sh
gcc -I/opt/sst/include -L/opt/sst/lib -Wl,-R,/opt/sst/lib \
    -o libpng-smoke tests/sunstorm-libpng-smoke.c -lpng16 -lz
./libpng-smoke
```
