# Test results: Cruise_control_manual

29-Dec-2026 16:59:38, MATLAB 24.2.0.3361896 (R2024b) Update 10

9 of 9 passed. REQ-03 covers the short press only.

## test_REQ01: PASS

```
80 km/h, all conditions OK   engaged = 1
  25 km/h, too slow            engaged = 0
  135 km/h, too fast           engaged = 0
  brake pressed                engaged = 0
  cruise switched off          engaged = 0
REQ-01 PASS
```

## test_REQ02: PASS

```
v_before =

     0


v_stored =

    67

REQ-02 PASS
```

## test_REQ03: PASS

```
plus_step =

     1


minus_step =

    -1


v_130 =

   130


v_top =

   130

REQ-03 PASS (short press only)
```

## test_REQ04: PASS

```
delay_ms =

     0


F_after =

     0

REQ-04 PASS
```

## test_REQ05: PASS

```
mode_before =

     1


mode_after =

     2


v_old =

    81


v_new =

    81

REQ-05 PASS
```

## test_REQ06: PASS

```
overshoot =

    0.2035


t_settle =

    2.4150


final_error =

    0.0131

REQ-06 PASS
```

## test_REQ07: PASS

```
a_up =

     2


a_down =

    -2


a_hill =

    0.5506

REQ-07 PASS
```

## test_REQ08: PASS

```
dip =

    1.5365


t_rec =

    8.7820

REQ-08 PASS
```

## test_REQ09: PASS

```
v_old =

    81


mode_mid =

     3


F_mid =

     0


v_mid =

    81


mode_end =

     2


v_end =

    81

REQ-09 PASS
```
