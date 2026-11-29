```
module load cadence/SSV/23.10.000
```

Мне надо выполнить:
```
make voltus.pgv
make voltus.static
make voltus.dynamic
```

Наверное.

Не наверное. Внезапно (никто в лабе не сказал об этом), мы пересели на другой PDK и поэтому надо по новой:

```
make genus.syn
make innovus.impl
make voltus.pgv
```

```
make voltus.static
```

Для просмотра:
```
make voltus.gui VOLTUS_GUI_POWER_DB="$PWD/run/voltus.static/out/static_power/static_power.db" VOLTUS_GUI_RAIL_STATE="$PWD/run/voltus.static/reports/static_rail/CORE_125C_avg_1"
```

![alt text](image.png)

Красивое...

```
make voltus.dynamic
```

Для просмотра:
```
make voltus.gui VOLTUS_GUI_POWER_DB="$PWD/run/voltus.dynamic/out/dynamic_power/dynamic_power.db" VOLTUS_GUI_RAIL_STATE="$PWD/run/voltus.dynamic/reports/dynamic_rail/CORE_125C_dynamic_1"
```

![alt text](image-1.png)

Красивое...

Были ошибки:
```
**ERROR: (IMPSYT-6790):	Failed to load file /home/krita/Desktop/digital_flow_2026/lab5/run/innovus_impl/db/DB.processing_unit.Route.enc/root.init
**ERROR: (IMPESI-4001):	CTE single analysis mode does not support SI analysis. It continues with -siAware false.
```

Я не знаю как их поправить, поэтому оставляю
