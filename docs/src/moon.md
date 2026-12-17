# The moon

## Full moons

Find all full moons in 2027:

```julia
using Almagest, Dates

t0 = cal_to_jd(2027, 1, 1)
synodic = 29 + 12/24 + 44/(24 * 60) + 3/(24 * 60 * 60) # 29 days, 12 hours, 44 minutes, 3 seconds
for i in 1:12
    jde = moon_nearest_phase(t0 + (synodic * i), 2) # 2 = full moon; returns dynamical time
    jd  = jde - deltaT_seconds(jde) / 86400  # TT -> UT
    year, month, day, hour, minute, second = jd_to_date(jd)
    println(DateTime(year, month, day, hour, minute, convert(Int, floor(second))))
end
```

The result (in UTC) are pretty close to [NASA Skycal](https://eclipse.gsfc.nasa.gov/SKYCAL)'s results:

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
```
