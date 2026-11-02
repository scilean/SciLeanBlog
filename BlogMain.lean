import VersoBlog
import SciLeanBlog.Front
import SciLeanBlog.Posts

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

/-- The output root is the root of the site, and `scripts/build_site.sh` uses only `blog/` and the
assets from it. A blog cannot be the root of a Verso `Site`: at this revision only a blog directory
is registered in the traversal, and generating a root blog reports an error. -/
def site : Site :=
  .page (%docName? SciLeanBlog.Front) (%doc? SciLeanBlog.Front)
    #[.blog "blog" (%docName? SciLeanBlog.Front) (%doc? SciLeanBlog.Front) SciLeanBlog.posts]

def main (args : List String) : IO UInt32 :=
  blogMain theme site (options := args)
