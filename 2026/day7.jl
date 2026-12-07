using Combinatorics, IterTools, Test

function part_1(instructions)
    instructionsbyname = Dict(instruction.name => instruction for instruction in instructions)
    coordinates = Dict{AbstractString,CartesianIndex}()
    locate(instructionsbyname["SHOVEL"], instructionsbyname, coordinates)
end

function locate(instruction::ExactInstruction, _, coordinates)
    get!(coordinates, instruction.name, instruction.location)
end

function locate(instruction::OffsetInstruction, instructions, coordinates)
    get!(coordinates, instruction.name) do
        from = locate(instructions[instruction.from], instructions, coordinates)
        from + instruction.offset
    end
end

function locate(instruction::BetweenInstructions, instructions, coordinates)
    get!(coordinates, instruction.name) do
        a = locate(instructions[instruction.a], instructions, coordinates)
        b = locate(instructions[instruction.b], instructions, coordinates)
        CartesianIndex(Tuple(a + b) .÷ 2)
    end
end

function part_2(instructions)
    0
end

parseinstructions(input) = map(parseinstruction, readlines(input))

function parseinstruction(instruction)
    parts = split(instruction, [' ', ','])
    "at" ∈ parts && return ExactInstruction(parts[1], CartesianIndex(parse(Int, parts[4]), parse(Int, parts[5])))
    "from" ∈ parts && return OffsetInstruction(parts[1], CartesianIndex(parse(Int, parts[3]), parse(Int, parts[4])), parts[6])
    "between" ∈ parts && return BetweenInstructions(parts[1], parts[4], parts[6])
    error("Unrecognized instruction: $instruction")
end

function solve(input)
    instructions = parseinstructions(input)
    part_1(instructions), part_2(instructions)
end

abstract type Instruction end
struct ExactInstruction <: Instruction name::AbstractString; location::CartesianIndex end
struct OffsetInstruction <: Instruction name::AbstractString; offset::CartesianIndex; from::AbstractString end
struct BetweenInstructions <: Instruction name::AbstractString; a::AbstractString; b::AbstractString end

const SAMPLE = """
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
    """

function test()
    part_1_sample, part_2_sample = solve(IOBuffer(SAMPLE))
    part_1, part_2 = solve("day7.txt")

    @testset "part 1" begin
        @test part_1_sample == CartesianIndex(10185, 13797)
        @test part_1 == CartesianIndex(17803, 19883)
    end

    @testset "part 2" begin
        @test part_2_sample == 0
        @test part_2 == 0
    end
end
