mean_of <- function(xs) sum(xs) / length(xs)

if (sys.nframe() == 0) print(mean_of(c(1, 2, 3, 4)))
