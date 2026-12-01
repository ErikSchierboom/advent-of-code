using DelimitedFiles, StatsBase, Test

part_1(ids) = prod(last(ids, 3))
part_2(ids) = prod(first(ids, 3))

parseids(input) = vec(readdlm(input, Int))
idssortedbycount(ids) = map(first, sort(collect(countmap(ids)); by=last))

function solve(input)
    ids = input |> parseids |> idssortedbycount
    return part_1(ids), part_2(ids)
end

const sample = "57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76"

function test()
    part_1_sample, part_2_sample = solve(IOBuffer(sample))
    part_1, part_2 = solve("day1.txt")

    @testset "part 1" begin
        @test part_1_sample == 186276
        @test part_1 == 147517440
    end

    @testset "part 2" begin
        @test part_2_sample == 193050
        @test part_2 == 333520242
    end
end
