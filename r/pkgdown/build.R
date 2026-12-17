# Keep the published source links on the commit that supplied the R release.
override <- list()
sha <- Sys.getenv("GITHUB_SHA")
if (nzchar(sha)) {
    repo <- paste(Sys.getenv("GITHUB_SERVER_URL"), Sys.getenv("GITHUB_REPOSITORY"), sep = "/")
    override$repo$url <- list(
        home = sprintf("%s/tree/%s/r", repo, sha),
        source = sprintf("%s/blob/%s/r/", repo, sha)
    )
}

pkg <- pkgdown::as_pkgdown("r", override = override)
pkgdown::check_pkgdown(pkg)
pkgdown::build_site_github_pages(pkg, install = TRUE)

# pkgdown can produce an empty changelog if it doesn't recognise the headings.
news <- xml2::read_html("r/docs/news/index.html")
if (!length(xml2::xml_find_all(news, "//main//h2"))) {
    stop("No changelog entries rendered. Check the version headings in r/NEWS.md.")
}
