// The files of a directory, when a symbolic link in it is an error: then no file outside of this directory can be read.
include lib.bool
include lib.list
include lib.uint64
include lib.uint64_proofs
include lib.uint64_rec
include lib.uint8
include lib.int32
include lib.array
include lib.string
include lib.chars
include lib.error
include lib.file
include http.safe_path
include http.parser

// The end of the name that begins at [i].
val rec #loop name_end : ∀o, sized64⟨o⟩ ⇒ str ⇒ uint64 ⇒ uint64 = fun k t i {
  case k { 0u64 → i | k + 1u64 → if i < length t && not (at t i =?₈ '/') { name_end k t (i + 1u64) } else { i } } }

#if windows
extern "windows.h" val c_is_link : ∀s∈c_string, {} ⇒ꜝ int32 =
  "({ DWORD a = GetFileAttributesA(s); a != INVALID_FILE_ATTRIBUTES && (a & FILE_ATTRIBUTE_REPARSE_POINT) ? 1 : 0; })"
extern "errno.h" val c_not_found : {} ⇒ꜝ int32 = "ENOENT"
// Is there a link between [root] and the end of the path [t]? The names before [i] are not links.
val rec has_link : ∀o, sized64⟨o⟩ ⇒ str → str → uint64 →ꜝ bool = fun k root t i {
  let j = name_end (sized (length t)) t i; let r = c_is_link (to_c (concat (root :: text t 0u64 j :: []))) {};
  if r =?ᵢ₃₂ 0i32 { if length t ≤ j { false } else { case k { 0u64 → true | k + 1u64 → has_link k root t (j + 1u64) } } } else { true } }
// Another program could put a link between the test and the opening: Windows has no function that does both.
val open_without_links : str → safe_path → fails⟨io_error⟩ →ꜝ fd = fun root t fail {
  if has_link (sized (length t)) root t 1u64 { fail { code = c_not_found {} } } else { open_regular (concat (root :: t :: [])) fail } }
val is_directory_without_links : str → safe_path →ꜝ bool = fun root t {
  if has_link (sized (length t)) root t 1u64 { false } else { is_directory (concat (root :: t :: [])) } }
#else
extern "fcntl.h errno.h" val c_open_directory : ∀s∈c_string, {} ⇒ꜝ fd = "({ int r = open(s, O_RDONLY | O_DIRECTORY | O_CLOEXEC); r < 0 ? -errno : r; })"
// The name [s] in the directory [d]: another directory, or a file if [is_file] is not 0. A link is an error.
extern "fcntl.h errno.h unistd.h sys/stat.h" val c_open_in : ∀d∈fd, ∀s∈c_string, ∀is_file∈int32, {} ⇒ꜝ fd =
  "({ struct stat a; int r = openat(d, s, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK | (is_file ? 0 : O_DIRECTORY));
      if (r < 0) r = errno == EMLINK ? -ELOOP : -errno; else if (is_file && (fstat(r, &a) || !S_ISREG(a.st_mode))) { close(r); r = -EINVAL; }
      r; })"
// Each directory is opened from the one before, and not from its name: so nobody can put a link in the meantime.
// [is_file] is for the last name.
val rec open_from : ∀o, sized64⟨o⟩ ⇒ bool → fd → str → uint64 → fails⟨io_error⟩ →ꜝ fd = fun k is_file d t i fail {
  let j = name_end (sized (length t)) t i; let last : bool = length t ≤ j;
  let kind : int32 = if last && is_file { 1i32 } else { 0i32 }; let r = c_open_in d (to_c (text t i j)) kind {}; close_file d; let f = opened r fail;
  if last { f } else { case k { 0u64 → f | k + 1u64 → open_from k is_file f t (j + 1u64) fail } } }
val open_without_links : str → safe_path → fails⟨io_error⟩ →ꜝ fd = fun root t fail {
  let d = opened (c_open_directory (to_c root) {}) fail; open_from (sized (length t)) true d t 1u64 fail }
val is_directory_without_links : str → safe_path →ꜝ bool = fun root t {
  let found : bool = try fail { let d = opened (c_open_directory (to_c root) {}) fail; let f = open_from (sized (length t)) false d t 1u64 fail; close_file f; true } with _ { false }; found }
#endif
