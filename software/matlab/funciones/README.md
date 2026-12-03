# funciones/ — una función por archivo

`jamming_figures.m` (un nivel arriba) es el panel: ajustes, DATA y una sección corta por figura. `jamming_figures_adc.m`
es el mismo panel con todos los cálculos en cuentas del ADC y G = cuentas × K recién al final (`adc_to_G`). Todo el cálculo y
todos los gráficos están acá. `help <función>` muestra qué hace y sus ajustes con los valores por defecto.

Ajustes: cada función recibe un struct (`s` en las figuras, `general`, `G_opts`, `floor_opts`... en DATA). Lo que no
se pone toma el valor por defecto escrito al principio de la función (`with_defaults`); un nombre mal escrito corta con
un error que lista los válidos.

## datos/ — lectura
| función | qué hace |
|---|---|
| `load_trials` | lee los ensayos (video `VP_*_conjunto.csv` / `_robots.csv` + sensor `R_*.csv`), recortados desde el fin del LED |
| `make_trials` | struct `T` con nombres en inglés, etiquetas, capa de la pared por cuadro |
| `add_positions` | agrega las posiciones por robot si DATA no las leyó |
| `read_sensor_log` | filas válidas de un `R_<código>.csv`, fin del LED, R del firmware |
| `read_control_log` | igual pero con todos los pulsos de LED y CLIP0/N (corridas de control sin video) |
| `sensor_config` | calibración y recortes de `datos/presion/config/<código>.json` |
| `r_feedback_list`, `r_feedback_table` | R_FEEDBACK de `calibracion.csv` (y comparación con el firmware) |
| `trial_mode`, `trial_labels`, `project_root` | modo del código, nombres legibles, carpeta del repo |

## calculos/ — lo que DATA guarda en `A`
| función | qué hace |
|---|---|
| `G_floor_windows` | piso sin contacto por ventana [cuentas] (fig. 6b, línea de base) |
| `apply_baseline` | resta la línea de base (por ensayo, por tramos o nada) |
| `apply_contact_floor` | `T.G` y `T.G_frame` + umbral de contacto de cada ensayo |
| `skewness_sweep`, `max_skewness_window` | asimetría de ΔG vs ΔT y ΔT de máxima asimetría |
| `jam_threshold` | V suavizada y umbral de atasco |
| `wall_robots` | robots en la pared por cuadro (tocando o en la capa) |
| `classify_jams`, `classify_states`, `state_increments` | atasco / libre por cuadro y por muestra del sensor |
| `jam_times` | duraciones de atascos, episodios lentos y tramos libres |
| `adc_baseline`, `adc_contact_floor`, `adc_skewness_sweep` | lo mismo que `apply_baseline`, `apply_contact_floor`, `skewness_sweep`, en cuentas del ADC (`T.counts`), para `jamming_figures_adc.m` |
| `adc_to_G` | último paso de `jamming_figures_adc.m`: G [µS] = cuentas × K (R_FEEDBACK de `calibracion.csv`) |
| `control_trials`, `control_compare` | las etapas del control como «ensayos» para correr las figuras de presión sin cambios (`control_etapas.m`) y tabla comparativa |
| `control_stages`, `stage_floor`, `pulse_steps`, `floor_scan`, `control_diagnosis` | corrida de control solo con sensor (`control_vacio.m`): etapas entre los 14 pulsos de LED (`stage_opts.omit` elige las que se omiten), piso por etapa, cambio del piso en cada pulso, detector de escalones y diagnóstico en consola |

## figuras/ — `fig_xxx(T, A, s, style)`
Cada una en 10–30 líneas, 0–3 ajustes, mismos datos que antes; los números por ensayo van a la consola.
1 `fig_V_distribution` · 2 `fig_V_ccdf` · 3 `fig_energy_distribution` · 4 `fig_occupancy` · 5 `fig_G_survival` ·
6 `fig_skewness_dG` · 6b `fig_G_floor` · 7 `fig_dG_histogram` · 8 `fig_hist2d_V_G` · 9 `fig_jam_G_survival` ·
10 `fig_jam_G_qq` · 11 `fig_t_survival` · 12 `fig_burst_survival` · 13 `fig_energy_wall_per_trial` ·
14 `fig_G_vs_wall` · 15 `fig_occupancy_states` · 16 `fig_V_time`

## util/
`with_defaults` (ajustes + valores por defecto), `make_style` (colores, leyenda, guardado), `trial_styles`,
`legend_by_mode`, `export_figure`, `set_figure_defaults`. Para dibujar: `trial_props` (color, trazo, Tag y nombre de
un ensayo), `plot_ccdf` (P(X ≥ x)), `plot_hist` (histograma en escalera), `draw_occupancy` (mapa de robots/cm²).

`cargar_datos.m` (un nivel arriba) queda para `figuras.m`: llama a estas funciones con la interfaz de antes.
