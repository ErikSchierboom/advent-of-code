using HiGHS, JuMP, Test

part_1(positions) = findcoordinates(positions, "SHOVEL")
part_2(positions) = findcoordinates(positions, "X")

findcoordinates(positions, name) = CartesianIndex(round.(Int, value.(positions[name]))...)

function solvepositions(input)
    m = Model(HiGHS.Optimizer)
    set_silent(m)

    points = Dict{String,Vector{VariableRef}}()
    point(n) = get!(points, n) do
        @variable(m, [1:2], base_name = n)
    end

    for instruction in readlines(input)
        parts = split(instruction, [' ', ','])
        if "at" ∈ parts
            @constraint(m, point(parts[1]) == parse.(Int, parts[4:5]))
        elseif "from" ∈ parts
            @constraint(m, point(parts[1]) == point(parts[6]) + parse.(Int, parts[3:4]))
        elseif "between" ∈ parts
            @constraint(m, 2point(parts[1]) == point(parts[4]) + point(parts[6]))
        end
    end

    optimize!(m)

    points
end

function solve(input)
    positions = solvepositions(input)
    part_1(positions), part_2(positions)
end

const SAMPLE = """
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
    X is between A and B
    """

function test()
    part_1_sample, part_2_sample = solve(IOBuffer(SAMPLE))
    part_1, part_2 = solve("day7.txt")

    @testset "part 1" begin
        @test part_1_sample == CartesianIndex(10185, 13797)
        @test part_1 == CartesianIndex(17803, 19883)
    end

    @testset "part 2" begin
        @test part_2_sample === CartesianIndex(10614, 13626)
        @test part_2 == CartesianIndex(15163, 11709)
    end
end
