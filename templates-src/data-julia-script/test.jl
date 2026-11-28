include("main.jl")
using Test
@test mean_of([2, 4]) == 3.0
