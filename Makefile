# PML must be installed ("make bin lib" and "sudo make install" in its directory), or: make PML=…/pml.exe PML_PATH=…
PML = pml
SOURCES = $(wildcard http/*.pml)

# A server for the files of the directory [site], on the port 8080.
pmlhttp: $(SOURCES) bench/files.pml
	$(PML) --quiet -c bench/files.pml -o $@

.PHONY: run test clean
run: pmlhttp
	./pmlhttp

test:
	PML=$(PML) sh test.sh

clean:
	rm -f pmlhttp http/*.pmi http/*.mem bench/*.pmi bench/*.mem tests/*.pmi tests/*.mem tests/compute/*.pmi tests/compute/*.mem
