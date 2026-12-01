# BADYG-S Cognitive Aptitudes: Multivariate Analysis

**English** · [Español](#es)

Individual final project for Multivariate Statistical Analysis, Pontificia Universidad Católica de Chile, 2026, followed by a post-submission review. Author: Maximiliano León.

How are cognitive aptitudes organized, do they differ by sex, and how well can students be grouped and classified by aptitude level? The project answers nine questions about the BADYG-S differential aptitude battery for 492 students, using MANOVA, factor analysis, canonical correlation, multivariate regression, principal components, k-means, ordinal logistic regression and discriminant analysis. The report is `informe.pdf` (in Spanish), and its executable source is `analisis_badyg.Rmd`.

## Key findings

- **One general factor, not two.** The six aptitude subtests (`X1`–`X6`) load on a single factor (loadings 0.60 to 0.77). A confirmatory model with separate reasoning (`X1`–`X3`) and aptitude (`X4`–`X6`) factors estimates their correlation above 1, so the two cannot be told apart. The first principal component of all nine subtests explains 47% of the variance and correlates 0.98 with `INTELI`.
- **Clear sex differences in most subtests, but not all.** Male students score higher on seven of the nine subtests (Cohen's d from 0.27 to 0.86, largest in oral story memory). There is no difference in visual-orthographic memory, and female students score slightly higher in difference discrimination (d = −0.24, not significant after Bonferroni). In the ordinal model, female students have about one third the odds of reaching a higher `INTELI` level (odds ratio 0.33), and age adds nothing (p = 0.12).
- **Memory and attention predict aptitude, but modestly.** The memory and attention subtests (`X7`–`X9`) explain 37% of the variance in `RAZONA` and 44% in `INTELI`. They classify the `INTELI` level correctly for 59.8% of students, above the 50.4% obtained by always predicting the most common level (p < 0.001), but agreement is modest (Cohen's κ = 0.31).
- **A continuum, not distinct profiles.** K-means groups students by overall level (high, medium, low), and the average silhouette of 0.16 shows the groups are slices of a continuum rather than separate types.

![Sex differences by subtest, Cohen's d with 95% confidence intervals](figuras/diferencias_sexo.png)

## Data

`Badygpaper.csv` (semicolon-separated): 492 students aged 15 to 18 (311 male, 181 female) and 14 columns, with no missing values.

| Variable | Description |
|---|---|
| `SUJETO` | Subject ID |
| `EDAD` | Age in years |
| `SEXO` | 1 = male, 2 = female |
| `X1`–`X9` | Subtest scores: verbal analogies, numerical series, figure matrices, sentence completion, numerical problems, figure fitting, oral story memory, visual-orthographic memory, difference discrimination |
| `RAZONA` | Reasoning: `X1 + X2 + X3` |
| `INTELI` | Intelligence: `X1` to `X6` summed |

Source: data from Altez, I., & Bazán, J. L. (2000), *Características psicométricas de la batería de aptitudes diferenciales Badyg-S renovado en estudiantes del bachillerato peruano*, Avances en Psicología, 8(1), 127–135, provided by the course.

## Questions, methods and results

| # | Question | Method | Result |
|---|---|---|---|
| 1 | Distribution and normality | Shapiro–Wilk; multivariate Q-Q plot of Mahalanobis distances (Wilson–Hilferty) | Every subtest departs from univariate normality (p < 0.05); the multivariate fit is acceptable (3.0% of distances beyond the 97.5% χ² quantile, vs. 2.5% expected) |
| 2 | Differences by sex | MANOVA (Pillai's trace), Box's M, Bonferroni-adjusted follow-up | Pillai = 0.239 (p < 2.2 × 10⁻¹⁶); seven of nine subtests differ |
| 3 | One or two latent factors | Exploratory factor analysis (ML, promax); confirmatory factor analysis in the review | One general factor (see the review below) |
| 4 | Reasoning vs. the other aptitudes | Canonical correlation, Bartlett's sequential test | Canonical correlations 0.78, 0.29 and 0.19, all significant |
| 5 | Predicting `RAZONA` and `INTELI` from `X7`–`X9` | Multivariate multiple regression | Adjusted R² = 0.37 and 0.44 |
| 6 | Number of components | PCA on standardized subtests | Two components (59.1% of the variance); the first is the general level |
| 7 | Groups of students | K-means (elbow method), silhouette | Three levels of one continuum (silhouette 0.16) |
| 8 | Aptitude level vs. age and sex | Ordinal logistic regression (cumulative link model) | Sex is associated with level (odds ratio 0.33); age is not |
| 9 | Classifying aptitude level | LDA vs. QDA, leave-one-out cross-validation | LDA 59.8% correct vs. a 50.4% baseline (κ = 0.31) |

![Confusion matrix of the linear discriminant analysis](figuras/clasificacion_lda.png)

## Post-submission review

`revision.R` reproduces each point, and its output is saved in `revision_resultados.txt`. The results above already include these corrections; `informe.pdf` is the version that was submitted.

1. **Factor structure (question 3).** The report's text describes loadings (0.58, 0.74, 0.45 and 0.55, 0.88, 0.53), a factor correlation of 0.62 and an RMSEA of 0.134 that do not match the output printed in the same report. The actual two-factor solution has an RMSEA of 0.109 and is improper: `X4` has a loading of 1.06 and a uniqueness of 0.005 (a Heywood case), so the second factor is essentially `X4` alone. The report's conclusion of two factors, reasoning and "memory and verbal knowledge", does not hold. A confirmatory factor analysis supports one general factor, and `X4`–`X6` are not memory subtests anyway (memory is `X7`–`X8`). For `X1`–`X3` alone, a one-factor model is just-identified, so its fit cannot be tested.
2. **Classification baseline (question 9).** The report compared the 59.8% accuracy with the 33.3% expected by chance across three classes. The classes are not balanced (25%, 50% and 25%), so always predicting "Medium" already gets 50.4% right. The model improves on that significantly but modestly (κ = 0.31). Its accuracy also does not validate the level cut-offs, which were set by the assignment.
3. **Regression fit (question 5).** The adjusted R² of 0.441 reported for both responses applies only to `INTELI`; for `RAZONA` it is 0.367.
4. **Principal components (question 6).** The correlations of the first component with `RAZONA` and `INTELI` were swapped: they are 0.92 and 0.98 in absolute value.
5. **Clustering (question 7).** The elbow method suggested three groups, but the average silhouette (0.16 for k = 3, and at most 0.26 for k from 2 to 6) shows weak cluster structure. This agrees with the report's own conclusion in question 9 that aptitude is a continuum.
6. **Wording (question 2).** Differences in mean scores between male and female students do not show that the test is biased. That would require a measurement-invariance or differential item functioning analysis, as the report's own recommendations say.
7. **Code.** In the linear-combination check, the `INTELI` result overwrote the `RAZONA` one, so both messages showed the same value. Both sums are exact, so no result changes.

## How to run

With `Badygpaper.csv` in the repository root:

- **Submitted analysis:** open `analisis_badyg.Rmd` in RStudio and knit it to PDF. The first chunk installs any missing packages. Knitting uses `xelatex`; without a LaTeX installation, TinyTeX works: `install.packages("tinytex"); tinytex::install_tinytex()`.
- **Post-submission review:** run `Rscript revision.R`. It writes `revision_resultados.txt` and the figures in `figuras/`, and needs these packages:

```r
install.packages(c("psych", "GPArotation", "lavaan", "MASS", "cluster", "ggplot2"))
```

## Files

```
README.md                  this file
analisis_badyg.Rmd         submitted analysis and report source (R Markdown)
revision.R                 post-submission review
revision_resultados.txt    output of revision.R
figuras/                   figures produced by revision.R
Badygpaper.csv             data
informe.pdf                submitted report
```

The post-submission review was done with AI assistance (Claude). Every number in it can be reproduced with `revision.R`.

---

<a id="es"></a>

# Aptitudes cognitivas BADYG-S: análisis multivariado

[English](#badyg-s-cognitive-aptitudes-multivariate-analysis) · **Español**

Trabajo final individual de Análisis Estadístico Multivariado, Pontificia Universidad Católica de Chile, 2026, con una revisión posterior a la entrega. Autor: Maximiliano León.

¿Cómo se organizan las aptitudes cognitivas, difieren según sexo y qué tan bien se puede agrupar y clasificar a los estudiantes por nivel de aptitud? El proyecto responde nueve preguntas sobre la batería de aptitudes diferenciales BADYG-S en 492 estudiantes, con MANOVA, análisis factorial, correlación canónica, regresión multivariada, componentes principales, K-means, regresión logística ordinal y análisis discriminante. El informe es `informe.pdf`, y su fuente ejecutable, `analisis_badyg.Rmd`.

## Hallazgos principales

- **Un factor general, no dos.** Los seis subtests de aptitud (`X1`–`X6`) cargan en un único factor (cargas de 0,60 a 0,77). Un modelo confirmatorio con factores separados de razonamiento (`X1`–`X3`) y de aptitudes (`X4`–`X6`) estima una correlación entre ellos mayor que 1, así que no se pueden distinguir. La primera componente principal de los nueve subtests explica el 47 % de la varianza y se correlaciona 0,98 con `INTELI`.
- **Diferencias por sexo claras en la mayoría de los subtests, pero no en todos.** Los hombres tienen puntajes más altos en siete de los nueve subtests (d de Cohen de 0,27 a 0,86, la mayor en memoria de relato oral). No hay diferencia en memoria visual ortográfica, y las mujeres puntúan algo más alto en discriminación de diferencias (d = −0,24, no significativa tras Bonferroni). En el modelo ordinal, las mujeres tienen cerca de un tercio de la chance de alcanzar un nivel más alto de `INTELI` (razón de odds 0,33), y la edad no aporta (p = 0,12).
- **La memoria y la atención predicen la aptitud, pero de forma modesta.** Los subtests de memoria y atención (`X7`–`X9`) explican el 37 % de la varianza de `RAZONA` y el 44 % de `INTELI`. Clasifican correctamente el nivel de `INTELI` del 59,8 % de los estudiantes, por sobre el 50,4 % que se obtiene prediciendo siempre el nivel más frecuente (p < 0,001), pero el acuerdo es modesto (κ de Cohen = 0,31).
- **Un continuo, no perfiles distintos.** K-means agrupa a los estudiantes por nivel general (alto, medio y bajo), y la silueta media de 0,16 muestra que los grupos son tramos de un continuo más que tipos separados.

![Diferencias por sexo en cada subtest, d de Cohen con intervalos de confianza del 95 %](figuras/diferencias_sexo.png)

## Datos

`Badygpaper.csv` (separado por punto y coma): 492 estudiantes de 15 a 18 años (311 hombres y 181 mujeres) y 14 columnas, sin valores faltantes.

| Variable | Descripción |
|---|---|
| `SUJETO` | Identificador del sujeto |
| `EDAD` | Edad en años |
| `SEXO` | 1 = masculino, 2 = femenino |
| `X1`–`X9` | Puntajes de los subtests: analogías verbales, series numéricas, matrices de figuras, completar oraciones, problemas numéricos, encajar figuras, memoria de relato oral, memoria visual ortográfica, discriminación de diferencias |
| `RAZONA` | Razonamiento: `X1 + X2 + X3` |
| `INTELI` | Inteligencia: suma de `X1` a `X6` |

Fuente: datos de Altez, I., y Bazán, J. L. (2000), *Características psicométricas de la batería de aptitudes diferenciales Badyg-S renovado en estudiantes del bachillerato peruano*, Avances en Psicología, 8(1), 127–135, entregados por el curso.

## Preguntas, métodos y resultados

| # | Pregunta | Método | Resultado |
|---|---|---|---|
| 1 | Distribución y normalidad | Shapiro-Wilk; Q-Q plot multivariado de distancias de Mahalanobis (Wilson-Hilferty) | Todos los subtests se apartan de la normalidad univariada (p < 0,05); el ajuste multivariado es aceptable (3,0 % de las distancias sobre el cuantil 97,5 % de la χ², frente al 2,5 % esperado) |
| 2 | Diferencias por sexo | MANOVA (traza de Pillai), M de Box, seguimiento con Bonferroni | Pillai = 0,239 (p < 2,2 × 10⁻¹⁶); siete de nueve subtests difieren |
| 3 | Uno o dos factores latentes | Análisis factorial exploratorio (MV, promax); análisis factorial confirmatorio en la revisión | Un factor general (ver la revisión) |
| 4 | Razonamiento frente a las demás aptitudes | Correlación canónica, test secuencial de Bartlett | Correlaciones canónicas 0,78, 0,29 y 0,19, todas significativas |
| 5 | Predecir `RAZONA` e `INTELI` con `X7`–`X9` | Regresión lineal múltiple multivariada | R² ajustado = 0,37 y 0,44 |
| 6 | Número de componentes | ACP con subtests estandarizados | Dos componentes (59,1 % de la varianza); la primera es el nivel general |
| 7 | Grupos de estudiantes | K-means (método del codo), silueta | Tres niveles de un mismo continuo (silueta 0,16) |
| 8 | Nivel de aptitud según edad y sexo | Regresión logística ordinal (modelo de enlaces acumulativos) | El sexo se asocia al nivel (razón de odds 0,33); la edad, no |
| 9 | Clasificar el nivel de aptitud | LDA frente a QDA, validación cruzada dejando uno fuera | LDA 59,8 % de aciertos frente a una línea base de 50,4 % (κ = 0,31) |

![Matriz de confusión del análisis discriminante lineal](figuras/clasificacion_lda.png)

## Revisión posterior a la entrega

`revision.R` reproduce cada punto, y su salida queda en `revision_resultados.txt`. Los resultados anteriores ya incluyen estas correcciones; `informe.pdf` es la versión entregada.

1. **Estructura factorial (pregunta 3).** El texto del informe describe cargas (0,58, 0,74, 0,45 y 0,55, 0,88, 0,53), una correlación entre factores de 0,62 y un RMSEA de 0,134 que no coinciden con la salida impresa en el mismo informe. La solución real de dos factores tiene un RMSEA de 0,109 y es impropia: `X4` tiene una carga de 1,06 y una unicidad de 0,005 (un caso Heywood), así que el segundo factor es prácticamente `X4` solo. La conclusión del informe, dos factores de razonamiento y de "memoria y conocimiento verbal", no se sostiene. Un análisis factorial confirmatorio apoya un factor general, y además `X4`–`X6` no son subtests de memoria (la memoria es `X7`–`X8`). Para `X1`–`X3` solos, un modelo de un factor está justo identificado, así que su ajuste no se puede contrastar.
2. **Línea base de la clasificación (pregunta 9).** El informe comparó el 59,8 % de aciertos con el 33,3 % esperable por azar con tres clases. Las clases no están balanceadas (25 %, 50 % y 25 %), así que predecir siempre "Medio" ya acierta el 50,4 %. El modelo mejora eso de forma significativa pero modesta (κ = 0,31). Su acierto tampoco valida los puntos de corte de los niveles, que venían dados por el enunciado.
3. **Ajuste de la regresión (pregunta 5).** El R² ajustado de 0,441 informado para ambas respuestas corresponde solo a `INTELI`; para `RAZONA` es 0,367.
4. **Componentes principales (pregunta 6).** Las correlaciones de la primera componente con `RAZONA` e `INTELI` estaban intercambiadas: son 0,92 y 0,98 en valor absoluto.
5. **Conglomerados (pregunta 7).** El método del codo sugirió tres grupos, pero la silueta media (0,16 con k = 3, y como máximo 0,26 con k entre 2 y 6) muestra una estructura de grupos débil. Esto coincide con la conclusión del propio informe en la pregunta 9: la aptitud es un continuo.
6. **Redacción (pregunta 2).** Que hombres y mujeres tengan medias distintas no muestra que el test esté sesgado. Para eso se necesita un análisis de invarianza de medición o de funcionamiento diferencial de los ítems, como dicen las propias recomendaciones del informe.
7. **Código.** En la comprobación de combinaciones lineales, el resultado de `INTELI` sobrescribía el de `RAZONA`, así que ambos mensajes mostraban el mismo valor. Las dos sumas son exactas, por lo que ningún resultado cambia.

## Ejecución

Con `Badygpaper.csv` en la raíz del repositorio:

- **Análisis entregado:** abra `analisis_badyg.Rmd` en RStudio y compílelo a PDF (Knit). El primer bloque instala los paquetes que falten. La compilación usa `xelatex`; si no tiene LaTeX, sirve TinyTeX: `install.packages("tinytex"); tinytex::install_tinytex()`.
- **Revisión posterior:** ejecute `Rscript revision.R`. Escribe `revision_resultados.txt` y las figuras de `figuras/`, y necesita estos paquetes:

```r
install.packages(c("psych", "GPArotation", "lavaan", "MASS", "cluster", "ggplot2"))
```

## Archivos

```
README.md                  este archivo
analisis_badyg.Rmd         análisis entregado y fuente del informe (R Markdown)
revision.R                 revisión posterior a la entrega
revision_resultados.txt    salida de revision.R
figuras/                   figuras generadas por revision.R
Badygpaper.csv             datos
informe.pdf                informe entregado
```

La revisión posterior a la entrega se hizo con apoyo de IA (Claude). Todas sus cifras se pueden reproducir con `revision.R`.
