using Test
using Almagest
using Aqua

@testset "Almagest" begin
    Aqua.test_all(Almagest)
    include("utils_tests.jl")
    include("calendar_tests.jl")
    include("coordinates_tests.jl")
    include("dynamical_tests.jl")
    include("Almagestnomy_tests.jl")
end
