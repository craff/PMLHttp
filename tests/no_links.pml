// A symbolic link is refused at each place of a path, and the other files are read.
include lib.bool
include lib.list
include lib.uint64
include lib.int32
include lib.string
include lib.string_print
include lib.error
include lib.file
include http.safe_path
include http.no_links

#if windows
// a link needs a privilege on Windows
extern "direct.h" val prepare : {} ⇒ꜝ int32 = "(_mkdir(\"pml_test_site\"), _mkdir(\"pml_test_site/sub\"), 0)"
extern "direct.h stdio.h" val clean : {} ⇒ꜝ int32 = "(remove(\"pml_test_site/sub/a.txt\"), _rmdir(\"pml_test_site/sub\"), _rmdir(\"pml_test_site\"), 0)"
#else
extern "sys/stat.h unistd.h" val prepare : {} ⇒ꜝ int32 =
  "(mkdir(\"pml_test_site\", 0700), mkdir(\"pml_test_site/sub\", 0700), symlink(\"sub\", \"pml_test_site/to_sub\"), symlink(\"a.txt\", \"pml_test_site/sub/to_a\"))"
extern "unistd.h" val clean : {} ⇒ꜝ int32 =
  "(unlink(\"pml_test_site/sub/to_a\"), unlink(\"pml_test_site/to_sub\"), unlink(\"pml_test_site/sub/a.txt\"), rmdir(\"pml_test_site/sub\"), rmdir(\"pml_test_site\"))"
#endif

val reads : str →ꜝ bool = fun t {
  if safe t { let found : bool = try fail { let f = open_without_links "pml_test_site" t fail; close_file f; true } with _ { false }; found } else { false } }
val is_there : str →ꜝ bool = fun t { if safe t { is_directory_without_links "pml_test_site" t } else { false } }
val test : bool → {} = fun b { if b { print "ok\n" } else { print "error\n" } }
val reads_or_not : str → bool →ꜝ {} = fun t wanted { let r = reads t; test (if r { wanted } else { not wanted }) }
val is_there_or_not : str → bool →ꜝ {} = fun t wanted { let r = is_there t; test (if r { wanted } else { not wanted }) }
val main : {} =
  let _ = prepare {};
  try fail {
    write_file "pml_test_site/sub/a.txt" "a" fail;
    reads_or_not "/sub/a.txt" true; reads_or_not "/sub/to_a" false; reads_or_not "/to_sub/a.txt" false; reads_or_not "/sub" false;
    reads_or_not "/sub/no_file" false; is_there_or_not "/sub" true; is_there_or_not "/to_sub" false; is_there_or_not "/sub/a.txt" false
  } with e { print_str (error_name e) };
  let _ = clean {}; {}
