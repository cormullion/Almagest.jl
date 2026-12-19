# Almagest.jl

![social media preview](docs/src/assets/almagest-social-media-preview.png)

| **Documentation**                                  | **Build Status**                          | **Tests and Coverage**          |
|:--------------------------------------------------:|:-----------------------------------------:|:-------------------------------:|
| [![][docs-stable-img]][docs-stable-url]            | [![Build Status][ci-img]][ci-url]         | [![][codecov-img]][codecov-url] |
| [![][docs-development-img]][docs-development-url]  | [![PkgEval][pkgeval-img]][pkgeval-url]    | [![Aqua QA](https://juliatesting.github.io/Aqua.jl/dev/assets/badge.svg)](https://github.com/JuliaTesting/Aqua.jl) |

## About this package

This module provies astronomical algorithms for finding out sun positions, moon phases, planet positions, etc. It implements some of the formulae published by the famous Jean Meeus, Belgian meteorologist and astronomer, an expert in celestial mechanics, spherical astronomy, and mathematical astronomy since the 1970s.

The Julia code in this package was written in 2014, just after I started learning Julia, for versions 0.2 and 0.3. It continues to work (with a few changes) in the latest version of Julia. I make no claims for its performance or accuracy! 

For a comprehensive library of astronomical routines, visit [JuliaAstro/AstroLib](https://github.com/JuliaAstro/AstroLib.jl).

## Example

Where is the moon at the moment?

```julia
using Almagest
using Dates

# London (Greenwich)
elevation = 11.0  # metres above sea level
set_latitude(deg2rad(51.5074))
set_longitude(deg2rad(-0.1278))

# get Julian Day for the current UTC time
jd = Dates.datetime2julian(Dates.now(Dates.UTC))

# find geocentric ecliptic coordinates and distance.
ecl_lon, ecl_lat, distance_km = moon_dimension3(jd)

# convert to geocentric equatorial coordinates.
ra_geo, dec_geo = ecl_to_equ(
    ecl_lon,
    ecl_lat,
    true_obliquity(jd))

# correct for the Moon's parallax to get its position as seen from London.
distance_au = distance_km / km_per_au
ra_topo, dec_topo = geocentric_to_topocentric(
    get_latitude(),
    elevation,
    get_longitude(),
    ra_geo,
    dec_geo,
    distance_au,
    jd,
)

# topocentric equatorial coordinates to horizontal coordinates.
hour_angle = mod2pi(
    apparent_sidereal_time_greenwich(jd) + get_longitude() - ra_topo
)
azimuth, altitude = Almagest.equ_to_horiz(hour_angle, dec_topo)

println("Time (UTC): \t $(Dates.now(Dates.UTC))")
println("RA:         \t $(rad2deg(ra_topo) / 15) hours")
println("Declination:\t $(rad2deg(dec_topo))°")
println("Azimuth:    \t $(rad2deg(azimuth))° (cw from north)") 
println("Altitude:   \t $(rad2deg(altitude))°")
println("Distance:   \t $(distance_km) km")
println("The Moon is $(altitude > 0 ? "above" : "below") the horizon.")
```

Typical output is:

```plain
Time (UTC):      2026-12-19T13:22:24.275
RA:              1.526857001286182 hours
Declination:     13.520653389134813°
Azimuth:         78.22202752792413° (cw from north)
Altitude:        7.928616565729535°
Distance:        375745.0039220683 km
The Moon is above the horizon.
```

## Reference

Jean Meeus, _Astronomical Algorithms_, second edition, 1998, Willmann-Bell, Inc.

[docs-development-img]: https://img.shields.io/badge/docs-development-blue.svg
[docs-development-url]: http://cormullion.github.io/Almagest.jl/dev/

[docs-stable-img]: https://img.shields.io/badge/docs-stable-blue.svg
[docs-stable-url]: http://cormullion.github.io/Almagest.jl/dev/

[codecov-img]: https://codecov.io/gh/cormullion/Almagest.jl/branch/master/graph/badge.svg
[codecov-url]: https://codecov.io/gh/cormullion/Almagest.jl

[ci-img]: https://github.com/cormullion/Almagest.jl/workflows/CI/badge.svg
[ci-url]: https://github.com/cormullion/Almagest.jl/actions?query=workflow%3ACI

[pkgeval-img]: https://perf.julialang.org/badges/pkgeval/Almagest.svg
[pkgeval-url]: https://perf.julialang.org/pkgeval/Almagest
