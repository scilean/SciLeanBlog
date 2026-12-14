# SciLeanBlog: map for agents

The blog of <https://scilean.github.io/blog/>. Public repository, so commit no local paths, tokens,
logs or internal notes.

- `posts/<number>/` is one post and one Lean project, with its own `lean-toolchain`, `lakefile.lean`
  and `lake-manifest.json`. Never bump the toolchain or the dependencies of a post. Posts are frozen.
  The number is the address of the post, `/blog/<number>/`. Numbers follow the publishing order, and the
  blog index orders posts of one day by them. Renumber only drafts.
- In a post, `Post.lean` is the post, `Front.lean` is a placeholder page Verso needs above the blog,
  and `BlogMain.lean` defines the site and puts the giscus script in the post template.
- `template/` is the starting point for a new post. It is the only project that follows new toolchains.
- `scripts/build_post.sh` builds one post into `_out/blog/<number>/`, or into `_out/drafts/<number>/`
  with `--drafts`, and writes the post's date into `.date` there for the blog index. The page gets its own copy of Verso's assets, and its links to them are rewritten,
  because posts from different Verso versions must not share asset files.
- The website repository `scilean/scilean.github.io` copies `_out/blog/*/` with its `scripts/update.sh`
  and writes the blog index itself. It also puts every post into the header, footer and style of the
  site, keeping only Verso's `<head>` assets and the post's `<main>`, so the theme in `BlogMain.lean`
  only decides what is inside `<main>` (and the giscus script there). The giscus settings point at that repository's discussions.

## Rules for posts

- A post's URL is its number, and its giscus thread is keyed by that URL. Never renumber a published post.
- Link to another post as `blog/<number>/`.
- Lean code needs a context. A `leanInit <name>` block starts one, and `lean <name>` blocks use it.
- A post that imports NumLean needs `moreLeancArgs := #["-mfma", "-ffp-contract=off"]` in its package.
