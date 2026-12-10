import VersoBlog
import Front
import Post

open Verso Genre Blog Output Html

/-- Comments through giscus, under each post only. Threads are keyed by the post's URL path. -/
def giscus : Html := .text false r#"<script src="https://giscus.app/client.js"
        data-repo="scilean/scilean.github.io"
        data-repo-id="R_kgDOVgJxnw"
        data-category="Announcements"
        data-category-id="DIC_kwDOVgJxn84DKN-d"
        data-mapping="pathname"
        data-strict="1"
        data-reactions-enabled="1"
        data-emit-metadata="0"
        data-input-position="top"
        data-theme="preferred_color_scheme"
        data-lang="en"
        data-loading="lazy"
        crossorigin="anonymous"
        async></script>"#

def theme : Theme :=
  { Theme.default with
    postTemplate := do return (← Theme.default.postTemplate) ++ giscus }

/-- A site with a blog of this one post. `scripts/build_post.sh` keeps only the post's page and Verso's
assets. A blog cannot be the root of a Verso `Site` at this revision, so it sits under a title page. -/
def site : Site :=
  .page (%docName? Front) (%doc? Front)
    #[.blog "blog" (%docName? Front) (%doc? Front)
      #[{ id := (%docName? Post), contents := (%doc? Post) }]]

def main (args : List String) : IO UInt32 :=
  blogMain theme site (options := args)
