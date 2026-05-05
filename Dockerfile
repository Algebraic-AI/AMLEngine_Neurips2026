FROM python:3.10-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        libgomp1 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN pip install --no-cache-dir cffi numpy networkx matplotlib

COPY . /app

RUN cd aml/aml_fast && python build_amlFastLibrary.py
RUN pip install --no-cache-dir -e .

WORKDIR /app/Examples
CMD ["sh", "-c", "case \"${EXAMPLE:-1}\" in \
        1) exec python example01_PatternRecognition.py ;; \
        2) exec python example02_Sudoku.py ;; \
        3) exec python example03_HamiltonianCycles.py ;; \
        *) echo \"Set EXAMPLE=1, 2, or 3 (got: $EXAMPLE)\"; exit 1 ;; \
    esac"]
