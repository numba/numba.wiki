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