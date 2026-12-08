using Test

function part_1(context)
    password = context.seed
    n = 1

    while length(password) < context.password_start + context.password_length
        password *= password[(n+n-1):-1:n]
        n += 1
    end

    password[context.password_start:(context.password_start+context.password_length-1)]
end

function part_2(context)
    0
end

function parsecontext(input)
    seed, start, length = readlines(input)
    Context(
        split(seed, ": ")[2],
        parse(Int, split(start, ": ")[2]),
        parse(Int, split(length, ": ")[2])
    )
end

function solve(input)
    context = parsecontext(input)
    part_1(context), part_2(context)
end

struct Context
    seed::String
    password_start::Int
    password_length::Int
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
        @test part_1_sample == "dceacbed"
        @test part_1 == "vhmwnmfnvhmfctvh"
    end

    @testset "part 2" begin
        @test part_2_sample === 0
        @test part_2 == 0
    end
end
