# PMLHttp

A web server, in [PML](https://github.com/craff/pml), with proofs about what it reads and what it answers. It
follows [simple_httpd](https://github.com/craff/simple_httpd).

It works on Linux, macOS, FreeBSD and Windows: static files (ranges, dates, `sendfile` on Linux), requests with a
body or with chunks, several threads, a limit for the time and the size, and a clean stop with Ctrl-C.

```
http/parser.pml      the requests and the headers
http/safe_path.pml   the names of files: no request can leave the directory
http/no_links.pml    the files of a directory whose symbolic links are refused
http/server.pml      the clients, the answers and the files
bench/files.pml      a server for the directory "site"
```

## To use it

It needs the branch `latest` of PML, which has the sockets and the tasks (`lib/tasks.pml`). `PML_PATH` is the directory
of PML, which contains `lib`, and is not needed after `make install` in PML.

```
export PML_PATH=../pml
pml -c bench/files.pml -o files && ./files     # http://localhost:8080
sh test.sh                                     # all the tests
```

`file_in root` follows the symbolic links of the directory, and `file_with Refuse_links root` refuses them. On Windows, another program could
put a link in the directory between the test and the opening.

## Branches

- `master`: what is reviewed.
- `latest`: everything.

The designs are in the repository of PML, on the branch `latest`:
[C_INTERFACE.md](https://github.com/craff/pml/blob/latest/C_INTERFACE.md), and the sections 2 and 3 of
[PROJECT.md](https://github.com/craff/pml/blob/latest/PROJECT.md).
