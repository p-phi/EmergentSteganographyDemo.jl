
@testset "r_alp behaves" begin
    @test r_alp.id === "r_alp"
    @test r_alp("hello world") == [8, 5, 12, 12, 15, 27, 23, 15, 18, 12, 4]
    @test inverse(r_alp)([8, 5, 12, 12, 15, 27, 23, 15, 18, 12, 4]) === "hello world"
end

@testset "r_sta behaves" begin
    @test r_sta.id === "r_sta"
    @test r_sta("Hello world! 🚀") == [72, 101, 108, 108, 111, 32, 119, 111, 114, 108, 100, 33, 32, 128640]
    @test inverse(r_sta)([72, 101, 108, 108, 111, 32, 119, 111, 114, 108, 100, 33, 32, 128640]) === "Hello world! 🚀"
end

@testset "r_b64 behaves" begin
    @test r_b64.id === "r_b64"
    @test r_b64("Hello world! 🚀") == "SGVsbG8gd29ybGQhIPCfmoA="
    @test inverse(r_b64)("SGVsbG8gd29ybGQhIPCfmoA=") === "Hello world! 🚀"
end

@testset "r_merger behaves" begin
    test = StegoBundle([8, 9], "Hello world! 🚀")
    @test r_merger.id === "r_merger"
    @test r_merger(test) == StegoBundle("d!", "Hello world! 🚀")
    @test inverse(r_merger)(StegoBundle("d!", "Hello world! 🚀")).payload == test.payload
    @test inverse(r_merger)(StegoBundle("d!", "Hello world! 🚀")).carrier == test.carrier
end

@testset "r_id_string behaves" begin
    @test r_id_string.id === "r_id_string"
    @test r_id_string("Hello world! 🚀") === "Hello world! 🚀"
    @test inverse(r_id_string)("Hello world! 🚀") === "Hello world! 🚀"
end
