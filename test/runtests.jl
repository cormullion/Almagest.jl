using Test
using Almagest
using Aqua

@testset "Almagest" begin
    Aqua.test_all(Almagest)
    include("utils.jl")
    include("calendar.jl")
    include("coordinates.jl")
    include("dynamical.jl")
    include("astronomy.jl")
end
