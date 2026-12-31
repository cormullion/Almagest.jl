# The moon

The algorithms in this package come from Jean Meeus,
*Astronomical Algorithms* (2nd edition 1998). You should refer
to this for all details about what is going on in the code.

## Current moon phase

```@example
using Almagest, Dates

jd = datetime2julian(Dates.now())
println(moon_illuminated_fraction_low(jd))
println(moon_illuminated_fraction_high(jd))
```

`moon_illuminated_fraction_low()` gives a low accuracy number describing the moon phase between 0 and 1. `moon_illuminated_fraction_high()` returns a tuple of the phase and the position angle of the moon's bright limb. [Meeus-1998: Chapter 48]

```@example




```

With a little bit of extra graphic work, you can easily generate a calendar of changing moon phases. (I use Luxor.jl to make these, but any plotting package would do.)

![2027 moon card](assets/moon-card.jpg)

## Full moons

Find all full moons in 2027. This uses the `moon_nearest_phase()` function.

```julia
using Almagest, Dates

t0 = cal_to_jd(2027, 1, 1)
# synodic month is 29 days, 12 hours, 44 minutes, 3 seconds
synodic = 29 + 12/24 + 44/(24 * 60) + 3/(24 * 60 * 60) 
for i in 1:12
    # 2 = full moon; returns dynamical time
    jde = moon_nearest_phase(t0 + (synodic * i), 2) 
    # TT -> UT
    jd  = jde - deltaT_seconds(jde) / 86400  
    year, month, day, hour, minute, second = jd_to_date(jd)
    println(DateTime(year, month, day, hour, minute, convert(Int, floor(second))))
end
```

The result (in UTC) in the left column are reasonably close to [NASA Skycal](https://eclipse.gsfc.nasa.gov/SKYCAL)'s results shown in the right column:

|Almagest.jl|NASA Skycal|
|---|---|
|2027-01-22T12:17:21|... 12:17|
|2027-02-20T23:23:34|... 23:23|
|2027-03-22T10:43:45|... 10:44|
|2027-04-20T22:27:07|... 22:27|
|2027-05-20T10:58:59|... 10:59|
|2027-06-19T00:44:23|... 00:44|
|2027-07-18T15:44:57|... 15:45|
|2027-08-17T07:28:41|... 07:29|
|2027-09-15T23:03:36|... 23:04|
|2027-10-15T13:47:03|... 13:47|
|2027-11-14T03:25:52|... 03:26|
|2027-12-13T16:08:47|... 16:09|

