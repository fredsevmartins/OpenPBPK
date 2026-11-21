# From the checkout: Rscript docs/figures/plot-exposure.R results
library(ggplot2)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop("Supply the results directory created by the workflow guide.")

sources <- c(reference = "oral-100", candidate = "oral-150")
labels <- c(reference = "100 mg per dose", candidate = "150 mg per dose")
profiles <- do.call(rbind, lapply(names(sources), function(scenario) {
  profile <- read.csv(file.path(args[1], sources[[scenario]], "profiles.csv"))
  profile$scenario <- labels[[scenario]]
  profile
}))
metrics <- read.csv(file.path(args[1], "comparison", "metrics.csv"))
window <- unique(metrics[c("window_start_h", "window_end_h")])
stopifnot(nrow(window) == 1L, setequal(metrics$scenario, names(sources)))
amount <- setNames(metrics$AUC_ode, metrics$scenario)
peaks <- data.frame(
  time_h = metrics$Tmax,
  plasma_mg_L = metrics$Cmax,
  scenario = labels[metrics$scenario]
)

figure <- ggplot(profiles, aes(time_h, plasma_mg_L, colour = scenario, linetype = scenario)) +
  annotate("rect", xmin = window$window_start_h, xmax = window$window_end_h,
           ymin = -Inf, ymax = Inf, fill = "#E8F2F6") +
  geom_vline(xintercept = unlist(window), colour = "#687D8C", linewidth = 0.4, linetype = "dotted") +
  geom_line(linewidth = 1.05) +
  geom_point(data = peaks, size = 2.4, show.legend = FALSE) +
  annotate("text", x = mean(unlist(window)), y = max(profiles$plasma_mg_L) * 1.08,
           label = sprintf("Exposure window  |  %g–%g h", window$window_start_h, window$window_end_h),
           colour = "#284B5B", fontface = "bold", size = 3.65) +
  scale_colour_manual(values = setNames(c("#216788", "#A94917"), labels)) +
  scale_linetype_manual(values = setNames(c("solid", "longdash"), labels)) +
  scale_x_continuous(breaks = seq(0, 24, 4), expand = expansion(mult = c(0, 0.02))) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.14))) +
  labs(
    title = "Comparing oral regimens in the same window",
    subtitle = sprintf("Integrated AUC of %.2f and %.2f mg·h/L for 100 and 150 mg per dose",
                       amount[["reference"]], amount[["candidate"]]),
    x = "Time (h)", y = "Venous plasma concentration (mg/L)",
    colour = NULL, linetype = NULL,
    caption = "Whole-body model · Illustrative compound · Doses at 0, 8 and 16 h\nPoints mark the sampled peaks within the shared window."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.background = element_rect(fill = "white", colour = NA),
    plot.margin = margin(15, 18, 12, 15),
    plot.title = element_text(face = "bold", colour = "#172638", size = 17),
    plot.subtitle = element_text(colour = "#344D60", margin = margin(b = 8)),
    plot.caption = element_text(hjust = 0, colour = "#465969", lineheight = 1.2),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    legend.position = "top",
    legend.justification = "left",
    legend.key.width = grid::unit(36, "pt"),
    legend.margin = margin(0, 0, 7, 0)
  )

ggsave("docs/figures/exposure-window.png", figure, width = 7.6, height = 4.5, dpi = 180, bg = "white")
