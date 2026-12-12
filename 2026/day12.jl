using Test

part_1(rooms) = execute(2026, instructions)
part_2(rooms) = 0

function solve(input)
    instructions = parserooms(input)
    part_1(instructions), part_2(instructions)
end

function parseroom(input)

end

function parserooms(input)

end

const SAMPLE = """
    Room "T":

    92tt9
    2929t
    TTt2T
    ttt29
    99t9t

    ##.##
    ##..#
    ..#..
    #...#
    ##.##


    Room "t":

    t9tt9
    9t2tt
    t9t9t
    tt22t
    9tt29

    ##.##
    ##..#
    ..#..
    #..##
    ##.##


    Room "9":

    92229
    ttt9t
    t2ttt
    t9t29
    9tt9t

    ##.##
    ###.#
    ..#..
    #.###
    ##.##


    Room "2":

    92299
    222t2
    222t2
    9t222
    29229

    ##.##
    #..##
    ..#..
    ##..#
    ##.##
    """

function test()
    part_1_sample, part_2_sample = solve(SAMPLE)
    part_1, part_2 = solve(read("day12.txt", String))

    @testset "part 1" begin
        @test part_1_sample == 3545
        @test part_1 == 8523187
    end

    @testset "part 2" begin
        @test part_2_sample == 0
        @test part_2 == 0
    end
end
