# Running CUDA examples

Note that the officially supported method is to use `conda`, and the following is then not required.

## On Ubuntu 16.04

The following is one method:

- install the CUDA Toolkit 8.0, into default location, ie /usr/local/cuda-8.0
- do `sudo apt-get install nvidia-visual-profiler`, to install the NVIDIA visual profiler

export hte following variables:
```
NUMBAPRO_LIBDEVICE=/usr/local/cuda-8.0/nvvm/libdevice
NUMBAPRO_NVVM=/usr/local/cuda-8.0/nvvm/lib64/libnvvm.so
```
It should now be possible to run test scripts, eg the one at http://numba.pydata.org/numba-doc/0.33.0/cuda/intrinsics.html should run ok now.