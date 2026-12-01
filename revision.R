# Revisión posterior a la entrega: verificaciones del análisis BADYG-S
#
# Este script no reemplaza a analisis_badyg.Rmd, que es el análisis entregado.
# Revisa los puntos del informe que no se sostenían y genera las figuras del README:
#   1. Diferencias por sexo como tamaño de efecto (pregunta 2)
#   2. Estructura factorial de X1-X6 (pregunta 3)
#   3. Componentes principales: correlación de CP1 con RAZONA e INTELI (pregunta 6)
#   4. Regresión multivariada: R² ajustado de cada respuesta (pregunta 5)
#   5. K-means: calidad de los grupos (pregunta 7)
#   6. Análisis discriminante frente a la clase mayoritaria (pregunta 9)
#
# Uso, desde la raíz del repositorio:  Rscript revision.R
# Salidas: revision_resultados.txt y las figuras en figuras/.

suppressPackageStartupMessages({
  library(psych)    # análisis factorial exploratorio
  library(lavaan)   # análisis factorial confirmatorio
  library(MASS)     # lda y qda
  library(cluster)  # silueta
  library(ggplot2)  # figuras
})

datos <- read.csv("Badygpaper.csv", sep = ";")
subtests <- paste0("X", 1:9)
dir.create("figuras", showWarnings = FALSE)
sink("revision_resultados.txt", split = TRUE)

titulo <- function(x) cat("\n", strrep("=", 70), "\n", x, "\n", strrep("=", 70), "\n", sep = "")
cat("Datos:", nrow(datos), "estudiantes;", sum(datos$SEXO == 1), "hombres y",
    sum(datos$SEXO == 2), "mujeres; edades", min(datos$EDAD), "a", max(datos$EDAD), "\n")


# 1. Diferencias por sexo como tamaño de efecto -------------------------------
# El MANOVA del informe muestra que hay diferencias; d de Cohen dice cuánto y en qué dirección.
titulo("1. Diferencias por sexo (d de Cohen: hombres - mujeres)")

nombres <- c(X1 = "X1 Verbal analogies", X2 = "X2 Numerical series", X3 = "X3 Figure matrices",
             X4 = "X4 Sentence completion", X5 = "X5 Numerical problems", X6 = "X6 Figure fitting",
             X7 = "X7 Oral story memory", X8 = "X8 Visual-orthographic memory",
             X9 = "X9 Difference discrimination")
alfa_bonf <- 0.05 / 9
efectos <- do.call(rbind, lapply(subtests, function(v) {
  h <- datos[datos$SEXO == 1, v]; m <- datos[datos$SEXO == 2, v]
  n1 <- length(h); n2 <- length(m)
  sp <- sqrt(((n1 - 1) * var(h) + (n2 - 1) * var(m)) / (n1 + n2 - 2))
  d <- (mean(h) - mean(m)) / sp
  ee <- sqrt((n1 + n2) / (n1 * n2) + d^2 / (2 * (n1 + n2)))
  data.frame(subtest = v, media_h = mean(h), media_m = mean(m), d = d,
             li = d - 1.96 * ee, ls = d + 1.96 * ee,
             p = t.test(h, m, var.equal = TRUE)$p.value)
}))
efectos$bonferroni <- efectos$p < alfa_bonf
print(transform(efectos, media_h = round(media_h, 2), media_m = round(media_m, 2),
                d = round(d, 2), li = round(li, 2), ls = round(ls, 2), p = signif(p, 3)),
      row.names = FALSE)
cat("Umbral de Bonferroni: alfa =", round(alfa_bonf, 4), "\n")

efectos$etiqueta <- factor(nombres[efectos$subtest], levels = rev(nombres))
efectos$significativo <- ifelse(efectos$bonferroni, "Significant after Bonferroni",
                                "Not significant after Bonferroni")
fig1 <- ggplot(efectos, aes(x = d, y = etiqueta)) +
  geom_vline(xintercept = 0, colour = "#9c9c9c", linewidth = 0.4) +
  geom_errorbarh(aes(xmin = li, xmax = ls), height = 0, colour = "#257de0", linewidth = 0.8) +
  geom_point(aes(shape = significativo), colour = "#257de0", fill = "#257de0", size = 3, stroke = 1.1) +
  scale_shape_manual(values = c("Significant after Bonferroni" = 21,
                                "Not significant after Bonferroni" = 1), name = NULL,
                     breaks = c("Significant after Bonferroni", "Not significant after Bonferroni")) +
  labs(title = "Sex differences by subtest",
       subtitle = "Cohen's d (male minus female) with 95% CI; positive values mean a higher male average",
       x = "Cohen's d", y = NULL,
       caption = "BADYG-S, 311 male and 181 female students. Bonferroni threshold: p < 0.0056.") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
        panel.grid.major.x = element_line(colour = "#ececec", linewidth = 0.3),
        plot.title = element_text(face = "bold", colour = "#191919"),
        plot.subtitle = element_text(colour = "#666666"), plot.caption = element_text(colour = "#666666"),
        axis.text = element_text(colour = "#191919"), legend.position = "top",
        legend.justification = "left", plot.title.position = "plot")
ggsave("figuras/diferencias_sexo.png", fig1, width = 8, height = 4.8, dpi = 200, bg = "white")


# 2. Estructura factorial de X1-X6 (pregunta 3) --------------------------------
titulo("2. Estructura factorial de X1-X6")

x16 <- datos[, paste0("X", 1:6)]
af_1f <- fa(x16, nfactors = 1, fm = "ml")
af_2f <- fa(x16, nfactors = 2, rotate = "promax", fm = "ml")

cat("\nAFE de 1 factor: cargas\n"); print(round(unclass(af_1f$loadings)[, 1], 2))
cat("\nAFE de 2 factores (promax): cargas, unicidades y correlación entre factores\n")
print(round(cbind(unclass(af_2f$loadings), unicidad = af_2f$uniquenesses), 3))
cat("Correlación entre factores:", round(af_2f$Phi[1, 2], 2), "\n")
cat("\nAjuste    TLI    RMSEA   RMSR\n")
cat(sprintf("1 factor  %.3f  %.3f   %.3f\n", af_1f$TLI, af_1f$RMSEA[1], af_1f$rms))
cat(sprintf("2 factores %.3f %.3f   %.3f\n", af_2f$TLI, af_2f$RMSEA[1], af_2f$rms))
cat("\nLa solución de 2 factores es impropia (caso Heywood): X4 tiene carga",
    round(max(abs(unclass(af_2f$loadings)["X4", ])), 3), "y unicidad",
    round(af_2f$uniquenesses["X4"], 3), ".\n",
    "El segundo factor queda definido casi solo por X4, así que no separa razonamiento de X4-X6.\n")

# AFC: el modelo teórico (razonamiento X1-X3 frente a X4-X6) contra un factor general
afc_1 <- cfa("general =~ X1 + X2 + X3 + X4 + X5 + X6",
             data = datos, std.lv = TRUE, estimator = "MLR")
afc_2 <- suppressWarnings(cfa("razonamiento =~ X1 + X2 + X3
                               aptitudes =~ X4 + X5 + X6",
                              data = datos, std.lv = TRUE, estimator = "MLR"))
indices <- c("chisq.scaled", "df", "cfi.robust", "tli.robust", "rmsea.robust", "srmr")
cat("\nAFC (estimador MLR):\n")
print(round(rbind(un_factor = fitMeasures(afc_1, indices), dos_factores = fitMeasures(afc_2, indices)), 3))
r_lat <- lavInspect(afc_2, "cor.lv")[1, 2]
cat("Correlación entre los factores latentes del modelo de 2 factores:", round(r_lat, 3), "\n")
cat("Una correlación mayor que 1 indica que los dos factores no se distinguen: los datos",
    "apoyan un factor general.\n")

cat("\nX1-X3: un factor con tres indicadores está justo identificado (gl =",
    fa(datos[, c("X1", "X2", "X3")], nfactors = 1, fm = "ml")$dof,
    "), así que su ajuste no se puede contrastar.\n")


# 3. Componentes principales (pregunta 6) --------------------------------------
titulo("3. Componentes principales de X1-X9")
acp <- prcomp(datos[, subtests], center = TRUE, scale. = TRUE)
cat("Valores propios:", round(acp$sdev^2, 2), "\n")
cat("Varianza explicada por CP1 y CP2:", round(100 * acp$sdev[1:2]^2 / 9, 1), "%\n")
cat("Correlación de CP1 con INTELI:", round(cor(acp$x[, 1], datos$INTELI), 3),
    "| con RAZONA:", round(cor(acp$x[, 1], datos$RAZONA), 3), "(el signo de CP1 es arbitrario)\n")
cat("Cargas de CP2:\n"); print(round(acp$rotation[, 2], 2))


# 4. Regresión multivariada (pregunta 5) ---------------------------------------
titulo("4. Regresión multivariada de RAZONA e INTELI sobre X7-X9")
mmlr <- lm(cbind(RAZONA, INTELI) ~ X7 + X8 + X9, data = datos)
for (r in c("RAZONA", "INTELI")) {
  s <- summary(mmlr)[[paste("Response", r)]]
  cat(sprintf("%-6s R2 ajustado = %.3f  F(3, %d) = %.1f\n", r, s$adj.r.squared,
              s$fstatistic[3], s$fstatistic[1]))
}


# 5. K-means (pregunta 7) ------------------------------------------------------
titulo("5. K-means sobre X1-X9 estandarizadas: silueta media")
z <- scale(datos[, subtests])
distancias <- dist(z)
for (k in 2:6) {
  set.seed(123)
  km <- kmeans(z, centers = k, nstart = 25)
  cat(sprintf("k = %d  silueta media = %.3f\n", k, mean(silhouette(km$cluster, distancias)[, 3])))
}
cat("Una silueta media bajo 0.25 indica que no hay una estructura de grupos clara:",
    "los grupos cortan un continuo de rendimiento.\n")


# 6. Análisis discriminante (pregunta 9) ---------------------------------------
titulo("6. LDA y QDA con X7-X9, validación cruzada dejando uno fuera")
nivel <- cut(datos$INTELI, breaks = c(-Inf, 51, 80, Inf),
             labels = c("Bajo", "Medio", "Alto"), ordered_result = TRUE)
print(table(nivel)); print(round(prop.table(table(nivel)), 3))
predictores <- datos[, c("X7", "X8", "X9")]
kappa_cohen <- function(tb) {
  po <- sum(diag(tb)) / sum(tb)
  pe <- sum(rowSums(tb) * colSums(tb)) / sum(tb)^2
  (po - pe) / (1 - pe)
}
base <- max(prop.table(table(nivel)))
for (metodo in c("lda", "qda")) {
  ajuste <- get(metodo)(predictores, nivel, CV = TRUE)
  tb <- table(Real = nivel, Predicho = ajuste$class)
  acierto <- sum(diag(tb)) / sum(tb)
  cat(sprintf("\n%s: acierto %.1f%%, kappa %.3f, sensibilidad por clase %s\n", toupper(metodo),
              100 * acierto, kappa_cohen(tb),
              paste(sprintf("%.0f%%", 100 * diag(tb) / rowSums(tb)), collapse = " / ")))
  print(tb)
  if (metodo == "lda") tb_lda <- tb
}
p_base <- binom.test(sum(diag(tb_lda)), sum(tb_lda), p = base, alternative = "greater")$p.value
cat(sprintf("\nClase mayoritaria (Medio): %.1f%%. LDA frente a esa línea base: p = %.2g\n",
            100 * base, p_base))
cat("La comparación correcta es con la clase mayoritaria, no con 1/3: con clases de 25/50/25%,",
    "predecir siempre 'Medio' ya acierta la mitad.\n")

niveles_en <- c(Bajo = "Low", Medio = "Medium", Alto = "High")
conf <- as.data.frame(tb_lda)
conf$Real <- factor(niveles_en[as.character(conf$Real)], levels = c("High", "Medium", "Low"))
conf$Predicho <- factor(niveles_en[as.character(conf$Predicho)], levels = c("Low", "Medium", "High"))
conf$porc_fila <- conf$Freq / ave(conf$Freq, conf$Real, FUN = sum)
conf$texto <- sprintf("%d\n(%.0f%%)", conf$Freq, 100 * conf$porc_fila)
conf$tinta <- ifelse(conf$porc_fila > 0.45, "white", "#191919")
acierto_lda <- sum(diag(tb_lda)) / sum(tb_lda)
fig2 <- ggplot(conf, aes(x = Predicho, y = Real, fill = porc_fila)) +
  geom_tile(colour = "white", linewidth = 1.5) +
  geom_text(aes(label = texto, colour = tinta), size = 4.2, lineheight = 0.9) +
  scale_colour_identity() +
  scale_fill_gradient(low = "#cce3fd", high = "#1757ac", limits = c(0, 1),
                      labels = function(x) paste0(100 * x, "%"), name = "Share of\nactual level") +
  labs(title = "Classifying INTELI level from memory and attention subtests",
       subtitle = sprintf("LDA with X7-X9, leave-one-out CV: %.1f%% correct vs. %.1f%% by always predicting Medium (kappa = %.2f)",
                          100 * acierto_lda, 100 * base, kappa_cohen(tb_lda)),
       x = "Predicted level", y = "Actual level",
       caption = "Levels: Low <= 51, Medium 52-80, High > 80 points. Cells: students (share of the actual level).") +
  coord_equal() +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), plot.title = element_text(face = "bold", colour = "#191919"),
        plot.subtitle = element_text(colour = "#666666", size = 9.5),
        plot.caption = element_text(colour = "#666666"), axis.text = element_text(colour = "#191919"),
        plot.title.position = "plot", plot.caption.position = "plot")
ggsave("figuras/clasificacion_lda.png", fig2, width = 8, height = 5.6, dpi = 200, bg = "white")


titulo("Entorno")
cat(R.version.string, "\n")
for (p in c("psych", "lavaan", "MASS", "cluster", "ggplot2"))
  cat(p, as.character(packageVersion(p)), "\n")
sink()
