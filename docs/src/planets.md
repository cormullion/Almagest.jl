# Planet positions

The algorithms in this package come from Jean Meeus,
*Astronomical Algorithms* (2nd edition 1998). You should refer
to this for all details about what is going on in the code.

## Where's Mars now?

```@example
using Almagest, Dates, Luxor

ut = DateTime(Dates.now())
jd_ut = Dates.datetime2julian(ut)
# dynamical time
jd_tt = jd_ut + deltaT_seconds(jd_ut) / 86400   

# London, Greenwich
set_latitude(deg2rad(51.477))
set_longitude(deg2rad(0.0147))

ra, dec = geocentric_planet(jd_tt, "Mars", nut_in_lon(jd_tt),
true_obliquity(jd_tt), days_per_second)

H = apparent_sidereal_time_greenwich(jd_ut) + get_longitude() - ra
az, alt = equ_to_horiz(H, dec)                  
az_degrees, alt_degrees = rad2deg(az), rad2deg(alt)

println("UTC:  ", ut)
println("Mars: altitude $(round(alt_degrees; digits=2))°, azimuth $(round(az_degrees; digits=2))°")
println(alt_degrees > 0 ? "Above the horizon" : "Below the horizon")
```

## Looking for Jupiter and the Moon

This code finds the position of Jupiter in the sky, on a specific date and time, at a specific location on earth.

We're travelling to Torgau, Hartenfels Castle, in Saxony, Germany, and also going back in time to 20:00, on 8 October, 2022.

```@example
using Almagest, Dates, Luxor

planet = "Jupiter"

# Torgau, Germany
# using degrees/minutes/seconds
location = (dms_to_d(51, 33, 32.88), dms_to_d(-13, 0, 30.25))

function planet_position(name, dt_utc::DateTime, lat_deg, lon_deg)
    set_latitude(deg2rad(lat_deg))
    set_longitude(deg2rad(lon_deg))
    secs = second(dt_utc) + millisecond(dt_utc) / 1000
    jd_ut = date_to_jd(year(dt_utc), month(dt_utc), day(dt_utc), hour(dt_utc), minute(dt_utc), secs)
    # get dynamical time
    jd = jd_ut + deltaT_seconds(jd_ut) / 86400
    eps = true_obliquity(jd)
    dpsi = nut_in_lon(jd)
    # needs UT
    gst = apparent_sidereal_time_greenwich(jd_ut)
    ra, dec = geocentric_planet(jd, name, dpsi, eps, days_per_second)
    # local hour angle
    H = gst + get_longitude() - ra
    # azimuth from north, clockwise
    az, alt = equ_to_horiz(H, dec)
    return (ra, dec, az, alt)
end

ra_jupiter, dec_jupiter, az_jupiter, alt_jupiter = rad2deg.(planet_position(planet, Dates.DateTime(2022, 10, 8, 20, 0, 0), location...))

# and where was the moon?
jd_ut = date_to_jd(2022, 10, 8, 20, 0, 0)
jd = jd_ut + deltaT_seconds(jd_ut) / 86400
l, b, dist_km = moon_dimension3(jd)
eps = true_obliquity(jd)
dpsi = nut_in_lon(jd)
gst = apparent_sidereal_time_greenwich(jd_ut)
ra_moon, dec_moon = ecl_to_equ(l + dpsi, b, eps)
ra_t, dec_t = geocentric_to_topocentric(get_latitude(), 0, get_longitude(), ra_moon, dec_moon, dist_km / km_per_au, jd_ut)
az_moon, alt_moon = rad2deg.(equ_to_horiz(gst + get_longitude() - ra_t, dec_t))

@drawsvg begin
    background(Luxor.Colors.Oklch(0.1, 0.15, 230))
    sethue("white")
    chart = linechart(
        [az_jupiter, az_moon],
        [alt_jupiter, alt_moon],
        style = :scatter,
        xlims=(az_jupiter - 0.1, az_moon + 0.1)
    )

    # draw jupiter
    @layer begin
        translate(chart.positions[1][1])
        circle(O, 25, :clip)
        img = dirname(dirname(pathof(Almagest))) * "/docs/src/assets/jupiter-wikimedia.png"
        jupiter = readpng(img)
        scale(50/jupiter.width)
        placeimage(jupiter, centered = true)
    end
    
    # draw the moon
    @layer begin
        translate(chart.positions[1][2])
        img = dirname(dirname(pathof(Almagest))) * "/docs/src/assets/moon-wikimedia.png"
        moon = readpng(img)
        scale(50/moon.width)
        placeimage(moon, centered = true)
    end
end
```

We have a [photograph](https://commons.wikimedia.org/wiki/File:2022-10-08_Konjunktion_Mond_Jupiter.jpg) of the sky at this moment in time at this location, courtesy of user Radler59 on Wikipedia.

![conjunction](assets/1280px-2022-10-08_Konjunktion_Mond_Jupiter.jpg)

Our plot looks fairly close.

## Where is Pluto?

Pluto is a planet too, although we have to use a slightly different function to find it:

```@example
using Almagest, Dates, Luxor

planet = "Pluto"
# Greenwich
set_latitude(deg2rad(51.5074))
set_longitude(deg2rad(-0.1278))

jd_ut = cal_to_jd(Dates.now())
# dynamical time
jd = jd_ut + deltaT_seconds(jd_ut) / 86400                                    
eps = true_obliquity(jd)
dpsi = nut_in_lon(jd)
gst = apparent_sidereal_time_greenwich(jd_ut)
ra_pluto_rad, dec_pluto_rad = Almagest.apparent_pluto(jd, dpsi, eps)
# local hour angle
H = gst + get_longitude() - ra_pluto_rad                        
# azimuth from north, clockwise
az, alt = equ_to_horiz(H, dec_pluto_rad)    

println("Pluto")
println("RA :", rad2deg(ra_pluto_rad))
println("Dec :", rad2deg(dec_pluto_rad))
println("Azi ", rad2deg(az), "°")
println("Alt: ", rad2deg(alt), "°")
```

## Where is Mars?

This code finds the location of Mars.

```@example
using Almagest, Dates, Luxor

planet = "Mars"
# 
location = (dms_to_d(51, 33, 32.88), dms_to_d(-13, 0, 30.25))

# a few formatting utilities
format_hms(ra) = (
    h_m_s = fday_to_hms(ra / 2π);
    string(Int(h_m_s[1]), "h ", Int(h_m_s[2]), "m ",  h_m_s[3], "s ")
)

function format_dms(dec_rad)
    d, m, s = d_to_dms(abs(rad2deg(dec_rad)))
    return string(dec_rad < 0 ? "-" : "+", "$(d)° $(m)′ $(s)″", )
end

function compass(az_rad)
    return ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][mod1(round(Int, rad2deg(az_rad) / 45) + 1, 8)]
end

function planet_position(name, dt_utc::DateTime, lat_deg, lon_deg)
    set_latitude(deg2rad(lat_deg))
    set_longitude(deg2rad(lon_deg))
    secs  = second(dt_utc) + millisecond(dt_utc) / 1000
    # UT
    jd_ut = date_to_jd(year(dt_utc), month(dt_utc), day(dt_utc), hour(dt_utc), minute(dt_utc), secs)      
    # dynamical time
    jd    = jd_ut + deltaT_seconds(jd_ut) / 86400               
    eps   = true_obliquity(jd)
    dpsi  = nut_in_lon(jd)
    # needs UT
    gst   = apparent_sidereal_time_greenwich(jd_ut)             
    ra, dec = geocentric_planet(jd, name, dpsi, eps, days_per_second)
    # local hour angle
    H = gst + get_longitude() - ra
    az, alt = equ_to_horiz(H, dec)
    return (ra, dec, az, alt)
end

ra, dec, az, alt = planet_position(planet, Dates.DateTime(2022, 10, 8, 20, 0, 0), location...)

println(string(planet, "\n", 
    " Date:  ", Dates.DateTime(2022, 10, 8, 20, 0, 0), "\n",
    " RA:    ", format_hms(ra), "\n", 
    " Dec:  ",  format_dms(dec), "\n", 
    " Az:    ", rad2deg(az), "\n", 
    "   :    ", compass(az), "\n", 
    " Alt:  ", rad2deg(alt), "\n", 
    alt > 0 ? " above horizon" : "below horizon"))
```

Occasionally Mars does something interesting that occasional skywatchers might not notice - it appears to reverse its usually slow movement around the earth and starts going back the other way. This is Mars' *retrograde* motion. By finding the location of Mars at the same sidereal time every day, we can plot the loop it makes in its apparent journey.

```@example
using Almagest, Dates, Luxor

planet = "Mars"

# Greenwich
set_latitude(deg2rad(51.477))
set_longitude(deg2rad(0.0147))

function mars_position(name, jd_ut;
        latitude = deg2rad(51.477),
        longitude = deg2rad(0.0147))
    # to dynamical time
    jd    = jd_ut + deltaT_seconds(jd_ut) / 86400               
    eps   = true_obliquity(jd)
    dpsi  = nut_in_lon(jd)
    # needs UT
    gst   = apparent_sidereal_time_greenwich(jd_ut)
    ra, dec = geocentric_planet(jd, name, dpsi, eps, days_per_second)
    # local hour angle
    H = gst + longitude - ra                        
    # azimuth from north, clockwise
    az, alt = equ_to_horiz(H, dec)  
    return (ra, dec, az, alt)
end

positions = []

sidereal_day = dms_to_d(23, 56, 4)/24

for jd in cal_to_jd(Dates.DateTime(2026, 10, 1, 10, 0, 0)):sidereal_day:cal_to_jd(Dates.DateTime(2027, 7, 1, 0, 0, 0))
    ra, dec, az, alt = mars_position(planet, jd, latitude=get_latitude(), longitude = get_longitude())
    push!(positions, [julian2datetime(jd), rad2deg(az), rad2deg(alt)])
end

@drawsvg begin
    sethue("white")
    lc = linechart(
        getindex.(positions, 2),
        getindex.(positions, 3),
        xlabel="azimuth",
        color="red",
        ylabel="altitude",
        )

    l = length(positions)
    d1 = positions[begin]
    d2 = positions[convert(Int, floor(3l/4))]
    d3 = positions[convert(Int, floor(l/4))]
    d4 = positions[end]
    
    for d in (d1, d2, d3, d4) 
        pt = lc.topoint(d[2], d[3])
        dt = Dates.format(d[1], ISODateFormat)
        circle(pt, 5, :fill)
        label(dt, :N, pt)
    end
end
```
The plot shows the loop in the orbit, which would be noticeable to skilled astronomical observers over the course of a few months.

## The petals of Venus

From the Wikipedia:

>Earth and Venus have a near orbital resonance of 13:8 (Earth orbits eight times for every 13 orbits of Venus). Therefore, they approach each other and reach inferior conjunction in synodic periods of 584 days, on average. The path that Venus makes in relation to Earth viewed geocentrically draws a pentagram over five synodic periods, shifting every period by 144°. This pentagram of Venus is sometimes referred to as the petals of Venus due to the path's visual similarity to a flower.

Here's a quick visualization using Almagest.jl and Luxor.jl.

```@example
using Almagest, Dates, Luxor

function geocentric_venus(jd_ut)
    jd = jd_ut + deltaT_seconds(jd_ut) / 86400
    # VSOP87 wants dynamical time
    v = heliocentric_xyz(jd, "Venus")
    e = heliocentric_xyz(jd, "Earth")
    return v .- e
end

jd0 = cal_to_jd(DateTime(2026, 1, 1))

venusorbit = []

for day in 0:(365 * 8)
    jd = jd0 + day
    x, y, z = geocentric_venus(jd)
    dt = jd_to_date(jd)
    push!(venusorbit, (dt, Point(x, y)))
end

@drawsvg begin
    background("grey10")
    sethue("white")
    lc = linechart(
        last.(venusorbit),
        boundingbox = BoundingBox(),
        style = :scatter,
        aspectratio = 1,
        frame=:none,
        markersize=0.75,
        color="azure",
        xticks = :none,
        yticks = :none,
        # draw the Earth, geocentric :) 
        prolog = (lc) -> begin
            sethue("blue"); circle(O, 10, :fill)
            end
    )

    for dt in venusorbit
        d = first(dt)
        if d[2] == 1 && d[3] == 1
            pt = lc.topoint(last(dt)...)
            circle(pt, 5, :fill)
            label(string(d[1]), :e, pt, offset=20, leader=true)
        end
    end
end

```

## That Mars retrograde

This code draws a simple animated diagram of the orbits of the Earth and Mars, and illustrates the cause of the retrograde motion.

```julia
using Almagest, Dates, Luxor

function frame(scene, framenumber)
    jd = jd0 + framenumber
    xe, ye, ze = heliocentric_xyz(jd, "Earth")
    xm, ym, zm = heliocentric_xyz(jd, "Mars")
    yr, mn, _ = jd_to_cal(jd)[1:3]
    @layer begin
        sethue("yellow")
        circle(O, 20, :fill)
    end
    @layer begin
        sethue("grey50")
        circle(O, 120 * hypot(xe, ye), :stroke)
        circle(O, 120 * hypot(xm, ym), :stroke)
        fontsize(20)
        text(string(yr, "-", mn), O + (0, -30), halign=:center)
    end
    @layer begin
        sethue("blue")
        earthpoint = 120 * Point(xe, ye)
        circle(earthpoint, 10, :fill)
    end
    @layer begin
        sethue("red")
        marspoint = 120 * Point(xm, ym) 
        circle(marspoint, 10, :fill)
    end
    @layer begin
        sethue("green ")
        rule(earthpoint, marspoint)
    end
end

earthmars = Movie(600, 600, "earthmars")
jd0 = cal_to_jd(DateTime(2026, 10, 1))
animate(
    earthmars, [
        Scene(earthmars, frame, 0:365),
    ],
    framerate=20,
    createmovie = true,
    pathname = "/tmp/earth-mars-animationtest.mp4"
)
```

![earth mars orbits](assets/figures/earth-mars-animationtest.mp4)

The brief period of anticlockwise rotation of the green line is when the apparent position of Mars in the sky goes retrograde. This animation also shows the next Mars transfer window, in February 2027, when the two planets are closest together. If you're planning to go to Mars, start packing now!

## Nearest planet to earth

It's not immediately obvious that the nearest planet to Earth is often Mercury. This code finds the next time that Mercury is closer to Earth than all the other planets.

```@example
using Almagest, Dates

planets = ["Mercury", "Venus", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune"]

# distance in AU between earth and planet p
function distance(t, p)
    jd = cal_to_jd(t)
    # UT to dynamical time
    jd_tt = jd + deltaT_seconds(jd) / 86400
    return sqrt(sum(abs2, heliocentric_xyz(jd_tt, p) .- heliocentric_xyz(jd_tt, "Earth")))
end

function closest(t) 
    return argmin(p -> distance(t, p), planets)
end

function next_time(cond, t)
    while !cond(t + Day(1))
        t += Day(1)
    end
    while !cond(t)
        t += Hour(1)
    end
    return t
end

start = DateTime(2026, 12, 28, 15, 15)
from = next_time(t -> closest(t) == "Mercury", start)
to = next_time(t -> closest(t) != "Mercury", from)
println("Mercury is the closest to Earth from $from to $to UTC")
```