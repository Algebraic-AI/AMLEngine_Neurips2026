# AML Engine

An open AML engine for building models and performing inference.

The current version has been tested on Linux.

## Installation

### 1. Create a new Python environment (recommended)

### 2. Install dependencies:

- `cffi`
- `networkx` (only for `example03`)
- `matplotlib` (only for `example03`)

### 3. Compile C-extensions

``` bash
cd aml/aml_fast
python build_amlFastLibrary.py
```

### 4. Install AML library.

From the root folder, where `setup.py` is placed, run the following command:

``` bash
python -m pip install -e .
```

Note that the command ends with a dot.

### 5. Extra

If you plan to run `example04_mnist.py` you will need to obtain the MNIST dataset and place the files in `Examples/mnist_datasets` (the path can be modified in `MNIST.py`):

- `t10k-images-idx3-ubyte`
- `t10k-labels-idx1-ubyte`
- `train-images-idx3-ubyte`
- `train-labels-idx1-ubyte`

To run the Jupyter notebooks you'll need to install the following dependencies:

- `notebook` or `jupyterlab`
- `numpy`
- `matplotlib`
- `scikit-learn`
- `networkx`
- `mnists`

## Running with Docker

As an alternative to a local install, a `Dockerfile` is provided at the repository root that compiles the C extension and installs the library inside the image.

### 1. Build the image

``` bash
docker build -t aml-engine .
```

### 2. Run an example

The container's default command dispatches on the `EXAMPLE` environment variable, which selects one of examples `01` through `03`:

``` bash
docker run --rm aml-engine                  # defaults to example01_PatternRecognition
docker run --rm -e EXAMPLE=2 aml-engine     # example02_Sudoku
docker run --rm -e EXAMPLE=3 aml-engine     # example03_HamiltonianCycles
```

`example04_MNIST.py` is not wired into the default command because it requires the MNIST IDX files. To run it, mount the dataset directory and invoke the script directly:

``` bash
docker run --rm -v /path/to/mnist:/app/Examples/mnist_datasets aml-engine \
    sh -c "python example04_MNIST.py"
```

### 3. Stopping a running example

Press **Ctrl+C** in the terminal where `docker run` is foregrounded. The container's PID 1 is the Python interpreter (the CMD uses JSON-array form with `exec`), so SIGINT is delivered directly and Python exits cleanly.

From a separate terminal, you can also use:

``` bash
docker stop <container>     # graceful: SIGTERM, then SIGKILL after 10s
docker kill <container>     # immediate SIGKILL
```

Because the example commands above use `--rm`, the container is removed automatically once it exits. The `aml-engine` image remains cached on the host.

### 4. CPU compatibility

The image is built with `-msse2 -march=core-avx2`. On hosts without AVX2/SSE2 support, edit `aml/aml_fast/build_amlFastLibrary.py` (remove those flags) before building the image — see the troubleshooting note below.

## Troubleshooting

### When using the library I get "Illegal instruction (core dumped)"

It is possible that AVX or SSE are not supported.
If that is the case, remove the following lines from `build_amlFastLibrary.py`.

``` py
"-msse2",
"-march=core-avx2",
```
