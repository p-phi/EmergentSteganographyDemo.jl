const f = x -> x + 1
const g = y -> y - 1
const r1 = Rule("r1", f, g, Int, Int)

const h = x -> Char(x)
const i = y -> Int(y)
const r2 = Rule("r2", h, i, Int, Char)


const j = x -> StegoBundle(r2(x.payload + x.carrier), x.carrier)
const k = y -> StegoBundle(inverse(r2)(y.payload) - y.carrier, y.carrier)
const merger = Rule("merger", j, k, StegoBundle{Int, Int}, StegoBundle{Char, Int})

const payload = 96
const carrier = 100
const stego = StegoBundle(payload, carrier) 

@testset "Rule constructor behaves" begin
    @test r1.id === "r1"
    @test r1.bijection === BijectiveMorphism(f, g, Int, Int)
    @test r1 === Rule(BijectiveMorphism(f, g, Int, Int), "r1")
end

@testset "Rule can be called forward" begin
    @test r1(128) === 129
    @test r2(97) === 'a'
end

@testset "Rule can be called backward" begin
    @test inverse(r1)(129) === 128
    @test inverse(r2)('a') === 97
end

@testset "Rule can be composed forward" begin
    @test chain(r1,r2)(96) === 'a'
    @test (r2 ∘ r1)(96) === 'a'
end

@testset "Rule can be composed backward" begin
    @test inverse(chain(r1,r2))('a') === 96
    @test chain(inverse(r2),inverse(r1))('a') === 96
    @test inverse(r2 ∘ r1)('a') === 96
    @test (inverse(r1) ∘ inverse(r2))('a') === 96
end

@testset "applyEmergentSteganography behaves" begin
    rc = applyEmergentSteganography(r1, r1, merger, stego)
    @test  rc.key === 'Æ'
    @test reverseEmergentSteganography(rc, 100) === payload
end

