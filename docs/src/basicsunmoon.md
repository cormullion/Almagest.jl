# The Sun and Moon

The algorithms in this package come from Jean Meeus,
*Astronomical Algorithms* (2nd edition 1998). You should refer
to this for all details about what is going on in the code.

## The view from Reykjavik, Iceland

Problem: find the positions of the Sun and Moon in the sky over Reykjavik, Iceland, at 17:48 UT on 12 August 2026.

```@example
using Almagest, Dates

set_latitude(deg2rad(64.1355))
set_longitude(deg2rad(-21.8954)) # West is negative

# UT
jd_ut = date_to_jd(2026, 8, 12, 17, 48, 0)      
# dynamical time
jd    = jd_ut + deltaT_seconds(jd_ut) / 86400  
eps   = true_obliquity(jd)
dpsi  = nut_in_lon(jd)
gst   = apparent_sidereal_time_greenwich(jd_ut)

# Sun: apparent position
L, B, R = sun_dimension3(jd)
L += dpsi + aberration_low(R)
L, B = vsop_to_fk5(jd, L, B)
ra_sun, dec_sun = ecl_to_equ(L, B, eps)
az_sun, alt_sun = equ_to_horiz(gst + get_longitude() - ra_sun, dec_sun)

# Moon: apparent position, with parallax
l, b, dist_km = moon_dimension3(jd)
ra_moon, dec_moon = ecl_to_equ(l + dpsi, b, eps)
ra_t, dec_t = geocentric_to_topocentric(get_latitude(), 0, get_longitude(), ra_moon, dec_moon, dist_km / km_per_au, jd_ut)
az_moon, alt_moon = equ_to_horiz(gst + get_longitude() - ra_t, dec_t)

for (name, az, alt) in (
        ("Sun", az_sun, alt_sun), 
        ("Moon", az_moon, alt_moon)
        )
    println(name, 
        ": azimuth ", 
        round(rad2deg(az); digits=2),
        "°, altitude ", 
        round(rad2deg(alt); digits=2), "°")
end
```

The sun and moon are both are in the south-west and, unusually, in the same position in the sky. This was the day of the total solar eclipse - and the time of eclipse totality - which was visible from Reykjavik, Iceland, although I think it was mostly obscured by cloud.

## Analemma

Find the position in the sky of the sun at noon for every day in the year 2027, as seen from Heidelberg, in Germany, which has coordinates 49°25′N, 8°43′E. This example is based on a [blog post](https://giordano.github.io/blog/2017-11-12-analemma/) by Julia wizard Mosè Giordano.

```@example
using Almagest, Dates, TimeZones, Luxor

start_date = ZonedDateTime(2027, 1, 1, 12, 0, 0, tz"Europe/Berlin")
end_date = ZonedDateTime(2028, 1, 1, 12, 0, 0, tz"Europe/Berlin")

julian_dates = TimeZones.zdt2julian(start_date):TimeZones.zdt2julian(end_date)

function sun_az_alt(jd, latitude, longitude)
    set_latitude(latitude)
    set_longitude(longitude)
    eps = true_obliquity(jd)
    dpsi = nut_in_lon(jd)
    gst = apparent_sidereal_time_greenwich(jd)
    L, B, R = sun_dimension3(jd)
    L += dpsi + aberration_low(R)
    L, B = vsop_to_fk5(jd, L, B)
    ra_sun, dec_sun = ecl_to_equ(L, B, eps)
    az_sun, alt_sun = equ_to_horiz(gst + get_longitude() - ra_sun, dec_sun)
    return az_sun, alt_sun
end
set_latitude(deg2rad(dms_to_d(49, 25, 0)))
set_longitude(deg2rad(dms_to_d(8, 43, 0)))
positions = Array{Float64}[]
for d in julian_dates
    az, alt = sun_az_alt(d, get_latitude(), get_longitude())
    push!(positions, [rad2deg(az), rad2deg(alt)])
end

@drawsvg begin
    background("antiquewhite")
    linechart(first.(positions), 
        last.(positions),
        xlims = (160, 185),
        xlabel = "Azimuth", 
        ylabel = "Altitude",
        axisfont = 16, 
        title = "Analemma",
        xticks = 160:5:185,
        xformat = v -> string(v, "°"),
        yformat = v -> string(v, "°")
    )
end 
```

## The equation of time

The equation of time is the east-west component of the analemma. It gives the discrepancy between *apparent solar time*, which directly tracks the diurnal motion of the Sun, and *mean solar time*, which tracks the theoretical mean Sun's motion.

```@example 
using Almagest, Dates, Luxor
dates = Dates.DateTime(2027, 1, 1):Day(1):Dates.DateTime(2027, 12, 31)
eot = []
for d in dates
    push!(eot, (d, equation_time(datetime2julian(d))))
end

@drawsvg begin
    background("black")
    sethue("white")
    @layer begin
        linechart(
            first.(eot),
            title = "Equation of time",
            last.(eot),
            ylabel = "sun ahead (+) behind (−) mean",
            style = :line,
            color = "yellow",
            grid=true,
            zerolines = true,
            xtickangle = π/8,
            xticks = 12,
        )
    end
end 600 600
```