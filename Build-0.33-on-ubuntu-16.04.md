Tested in Docker:

```
sudo apt-get install -y llvm-3.9 git build-essential wget python python-dev python-pip zlib1g-dev
git clone https://github.com/numba/llvmlite -b v0.16.0
cd llvmlite
export LLVM_CONFIG=$(which llvm-config-3.9)
pip install ./
cd ..

git clone https://github.com/numba/numba -b 0.33.0
cd numba
pip install -r requirements.txt
python setup.py build_ext --inplace
python setup.py install
python -c 'import numba'
pycc -h
```

Expected outputs at end:
```
root@bc40ac02d1ca:/numba# python -c 'import numba'
root@bc40ac02d1ca:/numba# pycc -h
usage: pycc [-h] [-o OUTPUT] [-c | --llvm] [--header] [--python] [-d]
            inputs [inputs ...]

DEPRECATED - Compile Python modules to a single shared library

positional arguments:
  inputs       Input file(s)

optional arguments:
  -h, --help   show this help message and exit
  -o OUTPUT    Output file (default is name of first input -- with new ending)
  -c           Create object file from each input instead of shared-library
  --llvm       Emit llvm instead of native code
  --header     Emit C header file with function signatures
  --python     Emit additionally generated Python wrapper and extension module
               code in output
  -d, --debug  Print extra debug information
```