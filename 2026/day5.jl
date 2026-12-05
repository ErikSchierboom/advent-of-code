using Test

part_1(buttons) = sumofnumbers((_, buttons_to_press) -> length(buttons_to_press) > 3, buttons)
part_2(buttons) = sumofnumbers((value, _) -> value > 9999, buttons)

function sumofnumbers(stop, buttons)
    values = Set(pressbuttons([button]) for button in buttons)
    queue = [[button, next] for button in buttons for next in buttons]

    while !isempty(queue)
        buttons_to_press = popfirst!(queue)
        value = pressbuttons(buttons_to_press)

        if value in values || stop(value, buttons_to_press)
            continue
        end

        push!(values, value)
        append!(queue, [buttons_to_press; nextbutton] for nextbutton in buttons)
    end

    sum(values)
end

abstract type Button end
struct OctalButton <: Button end
struct BackspaceButton <: Button end
struct DivideButton <: Button divisor::Int end
struct MultiplyButton <: Button factor::Int end
struct ReplaceButton <: Button from::Char; to::Char end
struct DigitButton <: Button digit::Int end

pressbutton(display, ::OctalButton) = parse(Int, string(display, base=8))
pressbutton(display, ::BackspaceButton) = display ÷ 10
pressbutton(display, button::DivideButton) = display ÷ button.divisor
pressbutton(display, button::MultiplyButton) = display * button.factor
pressbutton(display, button::ReplaceButton) = parse(Int, replace(string(display), button.from => button.to))
pressbutton(display, button::DigitButton) = display * 10 + button.digit

pressbuttons(buttons) = foldl(pressbutton, buttons, init=0)

function parsebutton(input)
    if input == "[oct]"
        OctalButton()
    elseif input == "[bksp]"
        BackspaceButton()
    elseif input[2] == '/'
        DivideButton(parse(Int, input[3]))
    elseif input[2] == '*'
        MultiplyButton(parse(Int, input[3]))
    elseif input[3] == '-'
        ReplaceButton(input[2], input[5])
    else
        DigitButton(parse(Int, input[2]))
    end
end

parsebuttons(input) = map(parsebutton, split(input))

function solve(input)
    buttons = parsebuttons(input)
    part_1(buttons), part_2(buttons)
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
