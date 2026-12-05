using Test

function mininstructions(barcode)
    barcode = strip(barcode, '?')

    isempty(barcode) && return 1

    for numinstructions in 1:length(barcode)
        visitedindices = Set()
        generatesbarcode = true

        for color in "roygbv"
            colorindices = mod.(findall(==(color), barcode), numinstructions)
            if !isdisjoint(visitedindices, colorindices)
                generatesbarcode = false
                break
            end

            union!(visitedindices, colorindices)
        end

        generatesbarcode && return numinstructions
    end
end

part_1(barcodes) = sum(mininstructions, barcodes)
part_2(barcodes) = mininstructions(join(barcodes))

function solve(input)
    barcodes = readlines(input)
    part_1(barcodes), part_2(barcodes)
end

const SAMPLE = """
    rgbrgbrgbr
    ?rv
    o??v???y
    ??bg?v??
    ??b?????
    ???
    """

function test()
    part_1_sample, part_2_sample = solve(IOBuffer(SAMPLE))
    part_1, part_2 = solve("day4.txt")

    @testset "part 1" begin
        @test part_1_sample == 16
        @test part_1 == 8078
    end

    @testset "part 2" begin
        @test part_2_sample == 29
        @test part_2 == 1857
    end
end
