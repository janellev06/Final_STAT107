# Columns every candidates / winners file must contain
required_cols <- c("season", "player_name", "team_name", "games", "win_pct",
                   "pass_yds", "pass_td", "pass_int", "rush_yds", "rush_td")

# load_qb_data(): builds the modeling data. Reads the MVP-winning quarterbacks (mvp = 1) and the
# other quarterbacks who received MVP votes (mvp = 0), checks the columns, and stacks them.
# Input: winners_path, candidates_path - csv files with the columns in required_cols
# Output: one row per quarterback-season
load_qb_data <- function(winners_path = "MVP-winners_01-25.csv",
                         candidates_path = "candidates_01-25.csv") {
  w <- readr::read_csv(winners_path, show_col_types = FALSE)
  cand <- readr::read_csv(candidates_path, show_col_types = FALSE)
  for (d in list(w, cand)) {
    missing <- setdiff(required_cols, names(d))
    if (length(missing) > 0) stop("Missing columns: ", paste(missing, collapse = ", "))
  }
  keep <- c("season", "player_name", "team_name", "games", "win_pct", "comp_pct",
            "pass_yds", "pass_td", "pass_int", "sacks", "rush_yds", "rush_td")
  w$finish <- "1st"; w$mvp <- 1L
  cand$mvp <- 0L
  cols <- c(keep, "finish", "mvp")
  dplyr::bind_rows(w[, cols], cand[, cols]) |>
    dplyr::arrange(season, dplyr::desc(mvp))
}

# load_all_winners(): reads every quarterback AP MVP winner 2001-2025 (one row per winner; running-back winners excluded).
load_all_winners <- function(path = "MVP-winners_01-25.csv") {
  w <- readr::read_csv(path, show_col_types = FALSE)
  w$vote_share <- w$votes_won / w$votes_total
  w
}

# check_winners(): counts candidates, MVPs, and non-MVP candidates per season.
check_winners <- function(df) {
  df |>
    dplyr::group_by(season) |>
    dplyr::summarise(n_players = dplyr::n(), n_mvp = sum(mvp),
                     n_other = n_players - n_mvp, .groups = "drop")
}

# add_qb_features(): creates per-game and combined statistics and an MVP factor.
add_qb_features <- function(df) {
  df |>
    dplyr::mutate(
      pass_yds_pg  = pass_yds / games,
      pass_td_pg   = pass_td / games,
      pass_int_pg  = pass_int / games,
      rush_yds_pg  = rush_yds / games,
      td_int_ratio = pass_td / pmax(pass_int, 1),
      total_td     = pass_td + rush_td,
      mvp_flag     = mvp,
      mvp          = factor(mvp, levels = c(0, 1), labels = c("Other QB", "MVP"))
    )
}

# add_season_ranks(): ranks each QB within his season on chosen statistics
add_season_ranks <- function(df, stats, lower_is_better = "pass_int_pg") {
  for (s in stats) {
    sign <- if (s %in% lower_is_better) 1 else -1
    df[[paste0(s, "_rank")]] <- ave(sign * df[[s]], df$season,
                                    FUN = function(x) rank(x, ties.method = "min"))
  }
  df
}

# add_season_z(): z-scores each statistic within its season (adds columns ending in _z).
# Input: df - QB data; stats - character vector of column names
# Output: df with one new <stat>_z column per statistic
add_season_z <- function(df, stats) {
  for (s in stats) {
    df[[paste0(s, "_z")]] <- ave(df[[s]], df$season,
                                 FUN = function(x) as.numeric(scale(x)))
  }
  df
}

# rank_mvp(): in each season, the rank a score gives the real MVP (1 = top pick)
# Input: df - QB data with season and mvp_flag; score - a number for each row (higher = more likely MVP)
# Output: one row per season with the rank given to the real MVP
rank_mvp <- function(df, score) {
  df$score <- score
  out <- lapply(split(df, df$season), function(g) {
    data.frame(season = g$season[1],
               n_candidates = nrow(g),
               rank_of_mvp = rank(-g$score, ties.method = "min")[g$mvp_flag == 1])
  })
  do.call(rbind, out)
}

# summarize_picks(): how often the real MVP was the top pick (top1), in the top 3 (top3), and his average rank
summarize_picks <- function(ranks, name) {
  data.frame(model = name,
             top1 = mean(ranks$rank_of_mvp == 1),
             top3 = mean(ranks$rank_of_mvp <= 3),
             mean_rank = mean(ranks$rank_of_mvp))
}

# or_table(): odds ratios with 95% confidence intervals and p-values from a glm
or_table <- function(fit) {
  ci <- confint.default(fit)
  data.frame(term = names(coef(fit)),
             OR   = exp(coef(fit)),
             lo   = exp(ci[, 1]),
             hi   = exp(ci[, 2]),
             p    = summary(fit)$coefficients[, 4], row.names = NULL)
}
