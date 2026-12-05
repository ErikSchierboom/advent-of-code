using Test

function pressbuttons(buttons)
    display = 0

    for button in buttons
        if button == "[oct]"
            display = parse(Int, string(display, base=8))
        elseif button == "[bksp]"
            display = display ÷ 10
        elseif button[2] == '/'
            display = display ÷ parse(Int, button[3])
        elseif button[2] == '*'
            display *= parse(Int, button[3])
        elseif button[3] == '-'
            display = parse(Int, replace(string(display), button[2] => button[5]))
        else
            display = display * 10 + parse(Int, button[2])
        end
    end

    display
end

atmostthreepresses(buttons, initialbuttons) = Iterators.product(initialbuttons, buttons, buttons)
part_1(buttons, initialbuttons) = sum(unique(map(pressbuttons, atmostthreepresses(buttons, initialbuttons))))

function part_2(buttons, initialbuttons)
    values = Set(pressbuttons([button]) for button in initialbuttons)
    queue = [[button, next] for button in initialbuttons for next in buttons]

    while !isempty(queue)
        buttons_to_press = popfirst!(queue)
        value = pressbuttons(buttons_to_press)

        if value in values || value > 9999
            continue
        end

        push!(values, value)
        append!(queue, [buttons_to_press; nextbutton] for nextbutton in buttons)
    end

    sum(values)
end

function parsebuttons(input)
    buttons = split(input)

    # We only consider two buttons types initially, as the rest can't change the initial value
    initialbuttons = filter(button -> length(button) == 3 || button[2] == '0', buttons)

    (buttons, initialbuttons)
end

function solve(input)
    buttons, initialbuttons = parsebuttons(input)
    part_1(buttons, initialbuttons), part_2(buttons, initialbuttons)
end

const SAMPLE = "[9] [*9] [/2] [1->9] [oct] [bksp]"

solve(SAMPLE)

function test()
    part_1_sample, part_2_sample = solve(SAMPLE)
    part_1, part_2 = solve(read("day5.txt", String))

    @testset "part 1" begin
        @test part_1_sample == 4268
        @test part_1 == 19411
    end

    @testset "part 2" begin
        @test part_2_sample == 35332647
        @test part_2 == 40602650
    end
end
