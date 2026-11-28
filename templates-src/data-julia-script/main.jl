mean_of(xs) = sum(xs) / length(xs)

if abspath(PROGRAM_FILE) == @__FILE__
    println(mean_of([1, 2, 3, 4]))
end
