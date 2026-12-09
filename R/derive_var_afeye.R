#' Derive Affected Eye
#'
#' Derive Affected Eye (`AFEYE`) in occurrence datasets
#'
#' @param dataset Input dataset.
#'
#' @permitted [dataset]
#'
#' @param loc_var Location variable, usually `XXLOC`.
#'
#' @permitted [var]
#'
#' @param lat_var Laterality variable, usually `XXLAT`.
#'
#' @permitted [var]
#'
#' @param loc_vals `xxLOC` values for which `AFEYE` is derived.
#'
#' @permitted [char_vector]
#'
#' @details
#' Affected Eye is derived in the occurrence dataset using laterality and Study
#' Eye. This assumes Study Eye has already been added from ADSL.
#' The values of `STUDYEYE`, `lat_var`, `loc_var`, and `loc_vals` are converted
#' to uppercase for comparison. The recognized Study Eye and laterality values
#' are `"LEFT"`, `"RIGHT"`, and `"BILATERAL"`.
#'
#' @author Lucy Palmen
#'
#' @return The input occurrence dataset with Affected Eye (`AFEYE`) added.
#' @keywords der_occds
#' @export
#'
#' @examples
#' library(tibble)
#' library(admiral)
#'
#' adae1 <- tribble(
#'   ~STUDYID, ~USUBJID, ~STUDYEYE, ~AELOC, ~AELAT,
#'   "XXX001", "P01", "RIGHT", "EYE", "RIGHT",
#'   "XXX001", "P01", "RIGHT", "EYE", "LEFT",
#'   "XXX001", "P01", "RIGHT", "EYE", "",
#'   "XXX001", "P01", "RIGHT", "", "RIGHT",
#'   "XXX001", "P02", "LEFT", "", "",
#'   "XXX001", "P02", "LEFT", "EYE", "LEFT",
#'   "XXX001", "P04", "BILATERAL", "EYE", "RIGHT",
#'   "XXX001", "P05", "RIGHT", "EYE", "RIGHT",
#'   "XXX001", "P05", "RIGHT", "EYE", "BILATERAL",
#'   "XXX001", "P06", "BILATERAL", "", "",
#'   "XXX001", "P06", "BILATERAL", "", "RIGHT",
#'   "XXX001", "P07", "BILATERAL", "EYE", "BILATERAL",
#'   "XXX001", "P08", "", "EYE", "BILATERAL",
#'   "XXX001", "P09", "NONSENSE", "EYE", "BILATERAL",
#'   "XXX001", "P09", "BILATERAL", "EYE", "NONSENSE",
#'   "XXX001", "P09", "BILATERAL", "NONSENSE", "BILATERAL",
#'   "XXX001", "P10", "RIGHT", "EYE", "BOTH"
#' )
#'
#' derive_var_afeye(adae1, loc_var = AELOC, lat_var = AELAT)
#'
#' adae2 <- tribble(
#'   ~STUDYID, ~USUBJID, ~STUDYEYE, ~AELOC, ~AELAT,
#'   "XXX001", "P01", "RIGHT", "EYES", "RIGHT",
#'   "XXX001", "P02", "RIGHT", "RETINA", "LEFT",
#'   "XXX001", "P03", "LEFT", "", ""
#' )
#'
#' derive_var_afeye(adae2, loc_var = AELOC, lat_var = AELAT, loc_vals = c("EYES", "RETINA"))
derive_var_afeye <- function(dataset, loc_var, lat_var, loc_vals = "EYE") {
  seye_vals <- c("LEFT", "RIGHT", "BILATERAL")
  lat_vals <- c("LEFT", "RIGHT", "BILATERAL")

  loc_var <- assert_symbol(enexpr(loc_var))
  lat_var <- assert_symbol(enexpr(lat_var))
  assert_character_vector(loc_vals)

  assert_data_frame(dataset, required_vars = c(
    loc_var, lat_var,
    exprs(STUDYEYE)
  ))

  loc_vals <- toupper(loc_vals)

  tmp_studyeye <- admiraldev::get_new_tmp_var(dataset)
  tmp_lat <- admiraldev::get_new_tmp_var(dataset)
  tmp_loc <- admiraldev::get_new_tmp_var(dataset)

  dataset %>%
    mutate(
      !!tmp_studyeye := toupper(STUDYEYE),
      !!tmp_lat := toupper(!!lat_var),
      !!tmp_loc := toupper(!!loc_var)
    ) %>%
    mutate(AFEYE = case_when(
      !!tmp_studyeye %in% seye_vals & !!tmp_lat == "BILATERAL" &
        !!tmp_loc %in% loc_vals ~ "Both Eyes",
      !!tmp_studyeye == "BILATERAL" & !!tmp_lat %in% lat_vals &
        !!tmp_loc %in% loc_vals ~ "Study Eye",
      !!tmp_lat == !!tmp_studyeye & !!tmp_studyeye %in% seye_vals &
        !!tmp_lat %in% lat_vals & !!tmp_loc %in% loc_vals ~ "Study Eye",
      !!tmp_lat != !!tmp_studyeye & !!tmp_studyeye %in% seye_vals &
        !!tmp_lat %in% lat_vals & !!tmp_loc %in% loc_vals ~ "Fellow Eye",
      TRUE ~ NA_character_
    )) %>%
    remove_tmp_vars() %>%
    admiral_df(metadata_from = dataset)
}
