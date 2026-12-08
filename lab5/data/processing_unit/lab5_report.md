```
module load cadence/SSV/23.10.000
```

Сначала получаю нетлист и делаю размещение и трассировку для нового PDK.

```
make genus.syn
make innovus.impl
```

Далее идет всякое вольтовое:
```
make voltus.pgv
```

```
make voltus.static
```

![alt text](image.png)

Красивое...

```
make voltus.dynamic
```

Для просмотра статического анализа:
```
make voltus.gui VOLTUS_GUI_POWER_DB="$PWD/run/voltus.static/out/static_power/static_power.db" VOLTUS_GUI_RAIL_STATE="$PWD/run/voltus.static/reports/static_rail/CORE_125C_avg_1"
```

Для просмотра динамического анализа:
```
make voltus.gui VOLTUS_GUI_POWER_DB="$PWD/run/voltus.dynamic/out/dynamic_power/dynamic_power.db" VOLTUS_GUI_RAIL_STATE="$PWD/run/voltus.dynamic/reports/dynamic_rail/CORE_125C_dynamic_1"
```

![alt text](image-1.png)

Красивое...

Были ошибки:
```
**ERROR: (IMPESI-4001):	CTE single analysis mode does not support SI analysis. It continues with -siAware false.
```

Я не знаю как их поправить, поэтому оставляю
