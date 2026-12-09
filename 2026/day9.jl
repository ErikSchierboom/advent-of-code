using Test

const CONNECTS_TO = Dict(
    '|' => (CartesianIndex(-1, 0), CartesianIndex(1, 0)),
    '-' => (CartesianIndex(0, -1), CartesianIndex(0, 1)),
    'L' => (CartesianIndex(-1, 0), CartesianIndex(0, 1)),
    'J' => (CartesianIndex(-1, 0), CartesianIndex(0, -1)),
    'F' => (CartesianIndex(1, 0), CartesianIndex(0, 1)),
    '7' => (CartesianIndex(1, 0), CartesianIndex(0, -1))
)

const NEIGHBOR_OFFSETS = CartesianIndex.([(-1, 0), (0, 1), (1, 0), (0, -1)])

const PRINT_MILLISECONDS = Dict('|' => 2, '-' => 3, 'F' => 5, '7' => 7, 'L' => 11, 'J' => 13)

position_factor(coord) = 1 + (coord[1] - 1) + ((coord[2] - 1) * 1000)

tile_score(grid, coord) = PRINT_MILLISECONDS[grid[coord]] * position_factor(coord)

grid_score(grid) = sum(tile_score(grid, coord) for coord in findall(tile -> tile ∈ keys(CONNECTS_TO), grid))

part_1(grid) = grid |> infer_tiles |> grid_score
part_2(grid) = grid |> infer_tiles |> make_closed_circuit |> grid_score

is_complete_closed_circuit(grid, start) = check_circuit_length(grid, start, ==)
is_partial_closed_circuit(grid, start) = check_circuit_length(grid, start, !=)

function check_circuit_length(grid, start, compare)
    visited = falses(size(grid))
    coord = start
    prev = start

    while !visited[coord]
        visited[coord] = true
        current = coord

        for offset in get(CONNECTS_TO, grid[coord], ())
            if coord + offset != prev
                coord += offset
                break
            end
        end

        prev = current
    end

    coord == start && compare(count(visited), count(!=('#'), grid))
end

tile_at(grid, coord, offset) = get(grid, coord + offset, '#')
connected(grid, coord, offset) = -offset in get(CONNECTS_TO, tile_at(grid, coord, offset), ())
maybe_connected(grid, coord, offset) = tile_at(grid, coord, offset) == '.' || connected(grid, coord, offset)

function make_closed_circuit(grid, from=first(CartesianIndices(grid)))
    coord = findnext(==('.'), grid, from)
    if coord === nothing
        return is_complete_closed_circuit(grid, from) ? grid : nothing
    end

    fits(offsets) = all(NEIGHBOR_OFFSETS) do offset
        offset in offsets ? maybe_connected(grid, coord, offset) : !connected(grid, coord, offset)
    end

    options = (tile for (tile, offsets) in CONNECTS_TO if fits(offsets))
    for option in options
        grid[coord] = option
        if !is_partial_closed_circuit(grid, coord)
            result = make_closed_circuit(grid, coord)
            result !== nothing && return result
        end
        grid[coord] = '.'
    end

    nothing
end

function infer_tiles(grid)
    inferred = true

    while inferred
        inferred = false

        for coord in findall(==('.'), grid)
            inferred |= infer_tile(grid, coord)
        end
    end

    grid
end

function infer_tile(grid, coord)
    for ok in (connected, maybe_connected)
        options = [tile for (tile, offsets) in CONNECTS_TO if all(offset -> ok(grid, coord, offset), offsets)]
        if length(options) == 1
            grid[coord] = options[1]
            return true
        end
    end

    false
end

parsegrid(input) = stack(collect.(readlines(input)); dims=1)

function solve(input)
    grid = parsegrid(input)
    part_1(grid), part_2(grid)
end

const SAMPLE = """
    ...#..
    ......
    F...F.
    L..7..
    ......
    ...#..
    """

function test()
    part_1_sample, part_2_sample = solve(IOBuffer(SAMPLE))
    part_1, part_2 = solve("day9.txt")

    @testset "part 1" begin
        @test part_1_sample == 290521
        @test part_1 == 8058812105
    end

    @testset "part 2" begin
        @test part_2_sample == 662985
        @test part_2 == 8748481587
    end
end
