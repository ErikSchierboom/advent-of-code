using Test

function findletter(i, seed)
    seedlength = length(seed)

    while i > seedlength
        j = i - seedlength
        n = (isqrt(8j) + 1) ÷ 2
        k = j - n * (n - 1) ÷ 2
        i = 2n - k
    end

    seed[i]
end

function findpassword(seed, passwordstart, passwordlength)
    join(findletter(i, seed) for i in passwordstart:(passwordstart+passwordlength-1))
end

function parsecontext(input)
    seed, passwordstartstr, passwordlengthstr = map(line -> split(line, ": ")[2], readlines(input))
    seed, parse(Int, passwordstartstr), parse(Int, passwordlengthstr)
end

function solve(input)
    seed, passwordstart, passwordlength = parsecontext(input)
    findpassword(seed, passwordstart, passwordlength), findpassword(seed, passwordstart + 100_000_000_000_000, passwordlength)
end

const SAMPLE = """
    Seed: abcde
    Password start: 60
    Password length: 8
    """

function test()
    part_1_sample, part_2_sample = solve(IOBuffer(SAMPLE))
    part_1, part_2 = solve("day8.txt")

    @testset "part 1" begin
        @test part_1_sample === "dceacbed"
        @test part_1 === "vhmwnmfnvhmfctvh"
    end

    @testset "part 2" begin
        @test part_2_sample === "edebcaac"
        @test part_2 === "mwnctmhmwnctvhfm"
    end
end
