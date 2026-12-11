using Test

part_1(instructions) = execute(2026, instructions)
part_2(instructions) = sum(length, foldr(inverse, instructions, init=[2026:2026]))

function solve(input)
    instructions = parseinstructions(input)
    part_1(instructions), part_2(instructions)
end

abstract type Instruction end
struct AddLt <: Instruction value::Int64; limit::Int64 end
struct AddGt <: Instruction value::Int64; limit::Int64 end
struct SubLt <: Instruction value::Int64; limit::Int64 end
struct SubGt <: Instruction value::Int64; limit::Int64 end

execute(acc::Int64, instructions::Vector{Instruction}) = foldl(execute, instructions, init=acc)
execute(acc::Int64, instruction::AddLt) = acc < instruction.limit ? acc + instruction.value : acc
execute(acc::Int64, instruction::AddGt) = acc > instruction.limit ? acc + instruction.value : acc
execute(acc::Int64, instruction::SubLt) = acc < instruction.limit ? instruction.value - acc : acc
execute(acc::Int64, instruction::SubGt) = acc > instruction.limit ? instruction.value - acc : acc

inclusive(instruction::Union{AddLt,SubLt}) = typemin(Int64):(instruction.limit-1)
inclusive(instruction::Union{AddGt,SubGt}) = (instruction.limit+1):typemax(Int64)
exclusive(instruction::Union{AddLt,SubLt}) = instruction.limit:typemax(Int64)
exclusive(instruction::Union{AddGt,SubGt}) = typemin(Int64):instruction.limit

inverse(instruction::Union{AddLt,AddGt}, range::UnitRange{Int64}) = (range[begin]-instruction.value):(range[end]-instruction.value)
inverse(instruction::Union{SubLt,SubGt}, range::UnitRange{Int64}) = (instruction.value-range[end]):(instruction.value-range[begin])

function inverse(instruction::Instruction, ranges::Vector{UnitRange{Int64}})
    newranges = UnitRange{Int64}[]
    for range in ranges
        push!(newranges, intersect(range, exclusive(instruction)))
        push!(newranges, intersect(inverse(instruction, range), inclusive(instruction)))
    end
    merge(filter(!isempty, newranges))
end

function merge(ranges::Vector{UnitRange{Int64}})
    isempty(ranges) && return ranges

    sort!(ranges)

    merged = [ranges[1]]
    for range in ranges[2:end]
        lastrange = merged[end]
        if range.start <= lastrange.stop + 1
            merged[end] = lastrange.start:max(lastrange.stop, range.stop)
        else
            push!(merged, range)
        end
    end

    merged
end

parseinstruction(line) = begin
    parts = split(line)
    parts[4] == "+" && length(parts) < 6 && return AddLt(parse(Int64, parts[5]), typemax(Int64))
    parts[4] == "+" && parts[8] == "<" && return AddLt(parse(Int64, parts[5]), parse(Int64, parts[9]))
    parts[4] == "+" && parts[8] == ">" && return AddGt(parse(Int64, parts[5]), parse(Int64, parts[9]))
    parts[4] == "-" && length(parts) < 6 && return SubLt(parse(Int64, parts[3]), typemax(Int64))
    parts[4] == "-" && parts[8] == "<" && return SubLt(parse(Int64, parts[3]), parse(Int64, parts[9]))
    parts[4] == "-" && parts[8] == ">" && return SubGt(parse(Int64, parts[3]), parse(Int64, parts[9]))
end

parseinstructions(input) = map(parseinstruction, readlines(input))

const SAMPLE = """
    acc = acc + 48 if acc < 460
    acc = 1538 - acc
    acc = 2109 - acc if acc > 1055
    acc = acc + 513
    acc = acc + -8 if acc > 1554
    acc = 3937 - acc
    acc = 4773 - acc if acc > 2385
    acc = acc + 1 if acc > 2380
    acc = 4765 - acc if acc < 2382
    acc = acc + -1 if acc < 2384
    acc = 4769 - acc if acc < 2385
    acc = acc + -359
    """

function test()
    part_1_sample, part_2_sample = solve(IOBuffer(SAMPLE))
    part_1, part_2 = solve("day11.txt")

    @testset "part 1" begin
        @test part_1_sample == 3545
        @test part_1 == 8523187
    end

    @testset "part 2" begin
        @test part_2_sample == 40
        @test part_2 == 213349098628744
    end
end
