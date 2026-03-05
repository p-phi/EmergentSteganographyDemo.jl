@testset "The rmccg derivation" begin
    input = StegoBundle("hello", "Let me introduce you to the emergent steganography algorithm")
    rule_chain = applyEmergentSteganography(r_alp, r_id_string, r_merger, input)

    @testset "A Rule Chain can be derived from a payload and a carrier" begin
        @test rule_chain.key === "rmccg"
    end
    
    @testset "Given the matching Rule Chain and carrier, the payload can be derived" begin
        @test reverseEmergentSteganography(rule_chain, input.carrier) === "hello"
    end
    
    @testset "Given a different carrier, the same Rule Chain will not derive the original payload" begin
        @test reverseEmergentSteganography(rule_chain, "I can show you the emergent steganography algorithm") != "hello"
    end
end
