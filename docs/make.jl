using Documenter
using DocumenterTools: Themes
using DocumenterLandingPage
using DocumenterCodeBlocks
using Almagest

# Setup for doctests in docstrings
DocMeta.setdocmeta!(Almagest, :DocTestSetup, :(using Almagest))

println("Starting makedocs")

makedocs(
    modules  = [Almagest],
    sitename = "Almagest",
    plugins = [
        LandingPage(),
        CodeBlocks()
        ],
    warnonly = true,
    format   = Documenter.HTML(
        size_threshold = nothing,
        prettyurls = get(ENV, "CI", nothing) == "true",
        assets = ["assets/Almagest-docs.css"],
        collapselevel = 2,
    ),
    pages = [
        "Introduction" => "index.md",
        "Sun and Moon" => "basicsunmoon.md",
        "The Moon" => "moon.md",
        "Coordinates"  => "coordinates.md",
        "Time"         => "time.md",
        "Planets"      => "planets.md",
        "Pitfalls"     => "pitfalls.md",
        "Index"        => "functionindex.md"
    ],
)

println("Finished makedocs")

repo = "github.com/cormullion/Almagest.jl.git"
withenv("GITHUB_REPOSITORY" => repo) do
    deploydocs(
        repo = repo,
        target = "build",
        devbranch = "master", 
        push_preview = true,
        forcepush = true,
    )
end
