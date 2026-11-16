Запускаю Innovus и подгружаю скрипт:
```
make innovus
source $::env(FLOW_DIR)/steps.innovus.tcl
```

После чего базовая настройка и подгрузка floorplan:
```
user_init_design
global_net
user_read_floorplan
```

После чего начинаю играться с окружением, в лабе попросили сделать check_timing, делаю:
```
check_timing -verbose
```

Получаю на выходе ничего интересного.

Placement:
```
user_preplace
```

Эта команда я так понимаю просто репорты пишет, заодно еще подчищает все буферы с помощью `delete_buffer_trees` (а они там были?)
```
*summary: 69 instances (buffers/inverters) removed
```

Видимо были

Получила какие-то ворнинги:
```
**WARN: (IMPDB-2136):	Input term 'RESET_B' of  instance 'result_ff_reg[31]' does not connect to a 'TieHi ' net. The netlist is not correct or the net for connecting tie high/low signals is not specified. To resolve this problem, check your netlist or run connect_global_net to specify the tie high/low signal nets.
```
Хз что с этим делать

А еще:
```
Warning:
  There are 2 power/gnd nets that are not connected
```

Я выполняла `global_net`, так что тоже без понятия откуда такие ворнинги.

Короче ничего не понятно, делаю дальше:
```
user_place
```

Получила красоту:
![alt text](image.png)

```
report_congestion -overflow
```

> Usage: (12.2%H 9.3%V) = (2.378e+04um 1.647e+04um) = (6291 4356)
> Overflow: 0 = 0 (0.00% H) + 0 (0.00% V)
>
> Congestion distribution:
>
> Remain	cntH		cntV
> --------------------------------------
> --------------------------------------
>   1:	1	 0.04%	0	 0.00%
>   2:	5	 0.18%	1	 0.04%
>   3:	2	 0.07%	0	 0.00%
>   4:	6	 0.21%	3	 0.11%
>   5:	2795	99.50%	2805	99.86%

Вроде по кайфу всё, использование горизонтальных ресурсов составляет 12.2%, вертикальных — 9.3%. Overflow равно нулю в обоих направлениях

```
time_design -pre_cts
```
Показал положительные slack, продолжаем

```
user_clock_tree_synthesis
```

Выбрала показывать только клок в Net, результат какой-то... странный...
![alt text](image-1.png)

Запустила репорт для холда и сетапа, там все ок, но есть вот такое:
```
+----------------+-------------------------------+------------------+
|                |              Real             |       Total      |
|    DRVs        +------------------+------------+------------------|
|                |  Nr nets(terms)  | Worst Vio  |  Nr nets(terms)  |
+----------------+------------------+------------+------------------+
|   max_cap      |      0 (0)       |   0.000    |      0 (0)       |
|   max_tran     |      0 (0)       |   0.000    |      0 (0)       |
|   max_fanout   |     28 (28)      |    -24     |     28 (28)      |
|   max_length   |      0 (0)       |     0      |      0 (0)       |
+----------------+------------------+------------+------------------+
```

Выглядит грустно, в либе стоит `default_max_fanout: 8`, командой `report_constraint -all_violators -drv_violation_type max_fanout` можно посмотреть всех нарушателей.

![alt text](image-2.png)

Далее делаю
```
user_route
user_extract_rc
user_sta
```

> +--------------------+---------+---------+---------+
> |     Hold mode      |   all   | reg2reg | default |
> +--------------------+---------+---------+---------+
> |           WNS (ns):|  0.098  |  0.364  |  0.098  |
> |           TNS (ns):|  0.000  |  0.000  |  0.000  |
> |    Violating Paths:|    0    |    0    |    0    |
> |          All Paths:|   66    |   32    |   66    |
> +--------------------+---------+---------+---------+
> |typ                 |  0.098  |  0.364  |  0.098  |
> |                    |  0.000  |  0.000  |  0.000  |
> |                    |    0    |    0    |    0    |
> |                    |   66    |   32    |   66    |
> +--------------------+---------+---------+---------+

## Просмотр базы данных

Прописала
```
export ENV_DB = $(INNOVUS_IMPL_RUN_DIR)/db/DB.$(ENV_DESIGN).Route.enc
```

```
module load cadence/DDI/23.10.000
make innovus.debug
```

Дальше выполняю:
```
file mkdir ./reports/final

reset_parasitics
extract_rc

time_design -post_route -report_only -expanded_views \
    -report_dir ./reports/final -report_prefix final_setup

time_design -post_route -report_only -expanded_views -hold \
    -report_dir ./reports/final -report_prefix final_hold

report_timing -late -path_type full_clock -max_paths 1
report_timing -early -path_type full_clock -max_paths 1

check_place
check_connectivity -type all -out_file ./reports/final/connectivity.rpt
check_drc -check_only all -out_file ./reports/final/drc.rpt
```

Тут получилось около 50 DRC ошибок. Мне что-то с этим делать надо?

Для запуска всего флоу на 4:

```
make innovus.impl
```

Для запуска какой-то бд надо уточнить переменную
```
export ENV_DB = $(INNOVUS_IMPL_RUN_DIR)/db/DB.$(ENV_DESIGN).Route.enc
```
И потом
```
module load cadence/DDI/23.10.000
make innovus.debug
```
