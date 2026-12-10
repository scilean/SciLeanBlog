import Lake
open Lake DSL

/- One blog post, frozen at the toolchain it was written for. To use NumLean in the post, add

     require NumLean from git "git@github.com:scilean/NumLean.git" @ "<toolchain tag>"

   and `moreLeancArgs := #["-mfma", "-ffp-contract=off"]` to the package (every NumLean downstream
   needs them), then run `lake update NumLean`. -/
package BlogPost

-- Verso's blog genre (`VersoBlog`) comes with `verso-manual`. `reference-manual` has no `v4.34.1` tag,
-- and `v4.34.0` is its release for the 4.34 series.
require «verso-manual» from git
  "https://github.com/leanprover/reference-manual.git" @ "v4.34.0"

@[default_target]
lean_lib BlogPost where
  roots := #[`Front, `Post]
