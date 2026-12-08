# Derive Affected Eye

Derive Affected Eye (`AFEYE`) in occurrence datasets

## Usage

``` r
derive_var_afeye(dataset, loc_var, lat_var, loc_vals = "EYE")
```

## Arguments

- dataset:

  Input dataset.

  Permitted values

  :   a dataset, i.e., a `data.frame` or tibble

  Default value

  :   none

- loc_var:

  Location variable, usually `XXLOC`.

  Permitted values

  :   an unquoted symbol, e.g., `AVAL`

  Default value

  :   none

- lat_var:

  Laterality variable, usually `XXLAT`.

  Permitted values

  :   an unquoted symbol, e.g., `AVAL`

  Default value

  :   none

- loc_vals:

  `xxLOC` values for which `AFEYE` is derived.

  Permitted values

  :   a character vector, e.g. `c("EYE", "RETINA")`

  Default value

  :   `"EYE"`

## Value

The input occurrence dataset with Affected Eye (`AFEYE`) added.

## Details

Affected Eye is derived in the occurrence dataset using laterality and
Study Eye. This assumes Study Eye has already been added from ADSL. The
values of `STUDYEYE`, `lat_var`, `loc_var`, and `loc_vals` are converted
to uppercase for comparison. The recognized Study Eye and laterality
values are `"LEFT"`, `"RIGHT"`, and `"BILATERAL"`.

## Author

Lucy Palmen

## Examples

``` r
library(tibble)
library(admiral)

adae1 <- tribble(
  ~STUDYID, ~USUBJID, ~STUDYEYE, ~AELOC, ~AELAT,
  "XXX001", "P01", "RIGHT", "EYE", "RIGHT",
  "XXX001", "P01", "RIGHT", "EYE", "LEFT",
  "XXX001", "P01", "RIGHT", "EYE", "",
  "XXX001", "P01", "RIGHT", "", "RIGHT",
  "XXX001", "P02", "LEFT", "", "",
  "XXX001", "P02", "LEFT", "EYE", "LEFT",
  "XXX001", "P04", "BILATERAL", "EYE", "RIGHT",
  "XXX001", "P05", "RIGHT", "EYE", "RIGHT",
  "XXX001", "P05", "RIGHT", "EYE", "BILATERAL",
  "XXX001", "P06", "BILATERAL", "", "",
  "XXX001", "P06", "BILATERAL", "", "RIGHT",
  "XXX001", "P07", "BILATERAL", "EYE", "BILATERAL",
  "XXX001", "P08", "", "EYE", "BILATERAL",
  "XXX001", "P09", "NONSENSE", "EYE", "BILATERAL",
  "XXX001", "P09", "BILATERAL", "EYE", "NONSENSE",
  "XXX001", "P09", "BILATERAL", "NONSENSE", "BILATERAL",
  "XXX001", "P10", "RIGHT", "EYE", "BOTH"
)

derive_var_afeye(adae1, loc_var = AELOC, lat_var = AELAT)
#> # An admiral dataset
#> # A tibble: 17 × 9
#>    STUDYID USUBJID STUDYEYE    AELOC   AELAT tmp_var_1 tmp_var_2 tmp_var_3 AFEYE
#>    <chr>   <chr>   <chr>       <chr>   <chr> <chr>     <chr>     <chr>     <chr>
#>  1 XXX001  P01     "RIGHT"     "EYE"   "RIG… "RIGHT"   "RIGHT"   "EYE"     Stud…
#>  2 XXX001  P01     "RIGHT"     "EYE"   "LEF… "RIGHT"   "LEFT"    "EYE"     Fell…
#>  3 XXX001  P01     "RIGHT"     "EYE"   ""    "RIGHT"   ""        "EYE"     NA   
#>  4 XXX001  P01     "RIGHT"     ""      "RIG… "RIGHT"   "RIGHT"   ""        NA   
#>  5 XXX001  P02     "LEFT"      ""      ""    "LEFT"    ""        ""        NA   
#>  6 XXX001  P02     "LEFT"      "EYE"   "LEF… "LEFT"    "LEFT"    "EYE"     Stud…
#>  7 XXX001  P04     "BILATERAL" "EYE"   "RIG… "BILATER… "RIGHT"   "EYE"     Stud…
#>  8 XXX001  P05     "RIGHT"     "EYE"   "RIG… "RIGHT"   "RIGHT"   "EYE"     Stud…
#>  9 XXX001  P05     "RIGHT"     "EYE"   "BIL… "RIGHT"   "BILATER… "EYE"     Both…
#> 10 XXX001  P06     "BILATERAL" ""      ""    "BILATER… ""        ""        NA   
#> 11 XXX001  P06     "BILATERAL" ""      "RIG… "BILATER… "RIGHT"   ""        NA   
#> 12 XXX001  P07     "BILATERAL" "EYE"   "BIL… "BILATER… "BILATER… "EYE"     Both…
#> 13 XXX001  P08     ""          "EYE"   "BIL… ""        "BILATER… "EYE"     NA   
#> 14 XXX001  P09     "NONSENSE"  "EYE"   "BIL… "NONSENS… "BILATER… "EYE"     NA   
#> 15 XXX001  P09     "BILATERAL" "EYE"   "NON… "BILATER… "NONSENS… "EYE"     NA   
#> 16 XXX001  P09     "BILATERAL" "NONSE… "BIL… "BILATER… "BILATER… "NONSENS… NA   
#> 17 XXX001  P10     "RIGHT"     "EYE"   "BOT… "RIGHT"   "BOTH"    "EYE"     NA   

adae2 <- tribble(
  ~STUDYID, ~USUBJID, ~STUDYEYE, ~AELOC, ~AELAT,
  "XXX001", "P01", "RIGHT", "EYES", "RIGHT",
  "XXX001", "P02", "RIGHT", "RETINA", "LEFT",
  "XXX001", "P03", "LEFT", "", ""
)

derive_var_afeye(adae2, loc_var = AELOC, lat_var = AELAT, loc_vals = c("EYES", "RETINA"))
#> # An admiral dataset (class: ADSL (inferred))
#> # A tibble: 3 × 9
#>   STUDYID USUBJID STUDYEYE AELOC    AELAT   tmp_var_1 tmp_var_2 tmp_var_3 AFEYE 
#>   <chr>   <chr>   <chr>    <chr>    <chr>   <chr>     <chr>     <chr>     <chr> 
#> 1 XXX001  P01     RIGHT    "EYES"   "RIGHT" RIGHT     "RIGHT"   "EYES"    Study…
#> 2 XXX001  P02     RIGHT    "RETINA" "LEFT"  RIGHT     "LEFT"    "RETINA"  Fello…
#> 3 XXX001  P03     LEFT     ""       ""      LEFT      ""        ""        NA    
```
