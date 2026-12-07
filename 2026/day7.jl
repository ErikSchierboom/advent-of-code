using Combinatorics, HiGHS, JuMP, Test

abstract type Instruction end
struct ExactInstruction <: Instruction name::AbstractString; location::CartesianIndex end
struct OffsetInstruction <: Instruction name::AbstractString; offset::CartesianIndex; from::AbstractString end
struct BetweenInstruction <: Instruction name::AbstractString; a::AbstractString; b::AbstractString end

function part_1(instructions)
    # TODO: maybe return a dict from parseinstructions
    instructionsbyname = Dict(instruction.name => instruction for instruction in instructions)
    coordinates = Dict{AbstractString,CartesianIndex}()
    locate(instructionsbyname["SHOVEL"], instructionsbyname, coordinates)
end

const L = 1_000_000      # coordinates assumed to lie in [-L, L]
const M = 2L             # big-M for the "between" ordering trick

function part_2(instructions)
    m = Model(HiGHS.Optimizer)
    set_silent(m)

    # one (x, y) pair of continuous variables per name, created on first use
    P = Dict{String,Vector{VariableRef}}()
    pt(n) = get!(P, String(n)) do
        @variable(m, [1:2], lower_bound = -L, upper_bound = L, base_name = String(n))
    end

    for instruction in instructions
        if instruction isa ExactInstruction
            @constraint(m, pt(instruction.name) .== [instruction.location[1], instruction.location[2]])
        elseif instruction isa OffsetInstruction
            @constraint(m, pt(instruction.name) .== pt(instruction.from) .+ [instruction.offset[1], instruction.offset[2]])
        elseif instruction isa BetweenInstruction
            C, A, B = pt(instruction.name), pt(instruction.a), pt(instruction.b)
            @constraint(m, 2 .* C .== A .+ B)
        end
    end

    optimize!(m)
    is_solved_and_feasible(m) || error("No solution: $(termination_status(m))")

    haskey(P, "X") || return nothing          # e.g. the sample has no X

    print("shovel: ")
    print(CartesianIndex(round.(Int, value.(P["SHOVEL"]))...))
    println()

    CartesianIndex(round.(Int, value.(P["X"]))...)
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

function locate(instruction::BetweenInstruction, instructions, coordinates)
    get!(coordinates, instruction.name) do
        a = locate(instructions[instruction.a], instructions, coordinates)
        b = locate(instructions[instruction.b], instructions, coordinates)
        CartesianIndex(Tuple(a + b) .÷ 2)
    end
end

variables(instruction::ExactInstruction) = [instruction.name]
variables(instruction::OffsetInstruction) = [instruction.name, instruction.from]
variables(instruction::BetweenInstruction) = [instruction.name, instruction.a, instruction.b]

parseinstructions(input) = map(parseinstruction, readlines(input))

function parseinstruction(instruction)
    parts = split(instruction, [' ', ','])
    "at" ∈ parts && return ExactInstruction(parts[1], CartesianIndex(parse(Int, parts[4]), parse(Int, parts[5])))
    "from" ∈ parts && return OffsetInstruction(parts[1], CartesianIndex(parse(Int, parts[3]), parse(Int, parts[4])), parts[6])
    "between" ∈ parts && return BetweenInstruction(parts[1], parts[4], parts[6])
    error("Unrecognized instruction: $instruction")
end

function solve(input)
    instructions = parseinstructions(input)
    part_1(instructions), part_2(instructions)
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
    """

function test()
    part_1_sample, part_2_sample = solve(IOBuffer(SAMPLE))
    part_1, part_2 = solve("day7.txt")

    @testset "part 1" begin
        @test part_1_sample == CartesianIndex(10185, 13797)
        @test part_1 == CartesianIndex(17803, 19883)
    end

    @testset "part 2" begin
        @test part_2_sample === nothing
        @test part_2 == CartesianIndex(15163, 11709)
    end
end
