using EmergentSteganographyDemo
using Test
using BijectiveMorphisms

@testset "EmergentSteganographyDemo.jl" begin
    include("core.jl")
    include("rule_library.jl")
    include("rmccg_derivation.jl")
end
