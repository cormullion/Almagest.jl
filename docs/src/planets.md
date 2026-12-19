# Planet positions

## Where's Mars?

```@example
using Almagest, Dates

ut = DateTime(Dates.now())
jd_ut = Dates.datetime2julian(ut)
# dynamical time
jd_tt = jd_ut + deltaT_seconds(jd_ut) / 86400   

# Greenwich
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

## Looking for Jupiter

This code finds the position of Jupiter in the sky, on a specific date and time, at a specific location on earth.

We're travelling to Torgau, Hartenfels Castle, in Saxony, Germany, and also going back in time to 20:00, on 8 October, 2022.

```@example
using Almagest, Dates

planet = "Jupiter"

# Torgau, Germany
# Let's use degrees/minutes/seconds for a change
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
    jd_ut = date_to_jd(year(dt_utc), month(dt_utc), day(dt_utc), hour(dt_utc), minute(dt_utc), secs)      
    # get dynamical time
    jd    = jd_ut + deltaT_seconds(jd_ut) / 86400               
    eps   = true_obliquity(jd)
    dpsi  = nut_in_lon(jd)
    # needs UT
    gst   = apparent_sidereal_time_greenwich(jd_ut)             
    ra, dec = geocentric_planet(jd, name, dpsi, eps, days_per_second)
    # local hour angle
    H     = gst + get_longitude() - ra                        
    # azimuth from north, clockwise
    az, alt = equ_to_horiz(H, dec)                              
    return (ra, dec, az, alt)
end

ra_jupiter_rad, dec_jupiter, az_jupiter_rad, alt_jupiter_rad = planet_position(planet, Dates.DateTime(2022, 10, 8, 20, 0, 0), location...)

# and where was the moon?
jd_ut = date_to_jd(2022, 10, 8, 20, 0, 0)      
jd    = jd_ut + deltaT_seconds(jd_ut) / 86400  
l, b, dist_km = moon_dimension3(jd)
eps  = true_obliquity(jd)
dpsi = nut_in_lon(jd)
gst  = apparent_sidereal_time_greenwich(jd_ut)
ra_moon, dec_moon = ecl_to_equ(l + dpsi, b, eps)
ra_t, dec_t = geocentric_to_topocentric(get_latitude(), 0, get_longitude(), ra_moon, dec_moon, dist_km / km_per_au, jd_ut)
az_moon_rad, alt_moon_rad = equ_to_horiz(gst + get_longitude() - ra_t, dec_t)

# a quick plot using UnicodePlots
using UnicodePlots

scatterplot(
    [az_jupiter_rad, az_moon_rad], 
    [alt_jupiter_rad, alt_moon_rad], marker=['●', '●'],
    color=[:blue, :yellow], height=20, width=20)
```

We have a [photograph](https://commons.wikimedia.org/wiki/File:2022-10-08_Konjunktion_Mond_Jupiter.jpg) of the sky at this moment in time at this locationn, courtesy of user Radler59 on Wikipedia.

![conjunction](assets/1280px-2022-10-08_Konjunktion_Mond_Jupiter.jpg)

Our plot looks close.

## Where is Pluto?

Pluto is a planet too, although we have to use a slightly different function to find it:

```@example
using Almagest, Dates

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

# Where is Mars?

This code finds the location of Mars.

```@example
using Almagest, Dates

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
using Almagest, Dates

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
    push!(positions, [jd_to_date(jd), rad2deg(az), rad2deg(alt)])
end

using UnicodePlots
scatterplot(getindex.(positions, 2), getindex.(positions, 3))
```

The plot shows the loop in the orbit, which would be noticeable to skilled astronomical observers over the course of a few months.