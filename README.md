# SciLeanBlog

**This repository is the source code of the [SciLean blog](https://scilean.github.io/blog/)** on the SciLean website.

The blog of the SciLean projects, published at <https://scilean.github.io/blog/>. Posts are written with
Verso's blog genre, so every code example in a post is checked by Lean when the post is built.

Every post is its own Lean project in `posts/<number>/`, frozen at the toolchain it was written for. A
published post is never updated for a newer toolchain. Its page is built once and kept in the website
repository [scilean.github.io](https://github.com/scilean/scilean.github.io), and the project stays here
so the page can be rebuilt with the same toolchain if the text needs a fix.

## Write a post

Copy `template/` to `posts/<next number>/` and write `Post.lean`. To preview it, run

```sh
scripts/build_post.sh posts/<number> --drafts
```

and then `scripts/preview.sh` in the website repository, which shows the whole site with the drafts at
<http://localhost:8000/blog/>. A post that uses NumLean needs it in its `lakefile.lean`
(see the comment there), and then `lake exe cache get` in the post's directory.

## Publish a post

Set `date` in the post's metadata to the publishing date and remove `draft := true`. Then run
`scripts/build_post.sh posts/<number>`, and run `scripts/update.sh` in the website repository and commit
there. The URL of a post is its number, `/blog/001/`, and its comments are keyed by that URL, so never
renumber a published post. Posts link to each other as `blog/001/`.

Comments under the posts go through [giscus](https://giscus.app/) and are stored as discussions of
the website repository.
