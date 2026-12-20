
```@raw html
---
layout: home

hero:
  name: Almagest.jl
  text: algorithms for exploring the solar system
  actions:
    - theme: brand
      text: sun and moon motions
      link: basicsunmoon
    - theme: alt
      text: View on GitHub
      link: https://github.com/cormullion/Almagest.jl
  image:
    src: /assets/logo.png
    alt: Almagest.jl
    dark: /assets/logo.png # optional: a variant for dark themes
features:
  - icon:
      light: /assets/icon-1.png
      dark: /assets/icon-1.png
      alt: sun and stars
      wrap: true
    title: Basic tasks
    details: "find the position of the major and minor bodies in the solar system, for various locations on earth, and for different times throughout history"
    link: basicsunmoon
  - icon:
      light: /assets/icon-2.png
      dark: /assets/icon-2.png
      alt: colorful graphic
      wrap: true
    title: Moon
    details: "as the moon orbits the earth, keep a track of its position and its phases, for different times and dates"
    link: coordinates
  - icon:
      light: /assets/icon-3.png
      dark: /assets/icon-3.png
      alt: text handling
      wrap: true
    title: Planets
    details: "watch the nine planets as they wander through the night sky - with luck you'll be able to predict when and where they'll appear"
    link: planets
---
```

## About this package

The Almagest.jl package provides astronomical algorithms for finding out sun positions, moon phases, and the motion and location of the planets. It implements the formulae published by Jean Meeus, the famous Belgian meteorologist and astronomer, and a well-known expert in celestial mechanics, spherical astronomy, and mathematical astronomy.

The Julia code in this package was written in 2013 and 2014 as my first project using the then new-ish Julia language, for versions 0.2 and 0.3. The code continues to work (with a few changes) in the latest version of Julia, but I make no claims for its performance or accuracy though!

## Other packges

The [JuliaAstro](https://juliaastro.org) organization is the home for all the professional astronomers and astrophysicists working with Julia. You should be able to find professionally-developed Julia packages suitable for most astronomical tasks there.

!!! note

    The package name "Almagest" is a reference to the famous Almagest, an astronomical manual written nearly 2000 years ago by Claudius Ptolemaeus (Ptolemy), a Greek-Egyptian astronomer, mathematician, and geographer who lived in Alexandria. It was the basic guide to astronomical calculations for all Islamic and European astronomers until the beginning of the 17th century. The Almagest assumed a geocentric spherical cosmos and introduced the necessary trigonometry and tables that allowed Ptolemy to explain and predict the motions of the Sun, Moon, planets, and stars.
    
    Ptolemy proposed detailed geometric models for the motion of the five planets visible to the naked eye at any given time. Unfortunately, the Almagest wasn't scientifically correct in many ways, but it did serve as a foundation that was studied, improved, and challenged by subsequent scholars.
    
    Nicolaus Copernicus studied Ptolemy’s Almagest and drew on its mathematical astronomy. He then challenged its Earth-centered model in his **De revolutionibus**, which followed the Almagest’s structure but placed the Sun near the center, treating the Earth as an orbiting planet.

## Quickstart

### Sun positions

The following code finds the position in the sky of the sun, for a few times in Amsterdam:

```@example
using Almagest, Dates

times = DateTime(2023, 6, 21, 10):Hour(1):DateTime(2023, 6, 21, 15)

# Amsterdam: 52.3740°N, 4.8970°E
set_latitude(deg2rad(52.3740))
set_longitude(deg2rad(4.8970))

for time in times
    # find UT 
    jd_ut = cal_to_jd(time)
    # convert UT -> dynamical time
    jd = jd_ut + deltaT_seconds(jd_ut)/86400
    # find sun position; VSOP87, geocentric
    L, B, R = sun_dimension3(jd)                           
    # apparent longitude
    L += nut_in_lon(jd) + aberration_low(R)                
    L, B = vsop_to_fk5(jd, L, B)

    # find RA and dec
    ra, dec = ecl_to_equ(L, B, true_obliquity(jd))
    H = apparent_sidereal_time_greenwich(jd_ut) + get_longitude() - ra

    az, alt = equ_to_horiz(H, dec)
    azimuth, elevation = rad2deg(az), rad2deg(alt)
    zenith = 90 - elevation

    println(time)
    println("azimuth\t\t ", azimuth)
    println("elevation\t ", elevation)
    println("zenith\t\t ", zenith)
    println()
end
```

The results of this code are in the following table, in the left column. The values in the right column are generated (and listed on the README.md page) by the excellent package [SolarPosition.jl](https://github.com/JuliaAstro/SolarPosition.jl), a professional astronomical library which includes more of the adjustments that are required for high-precision results.

|Almagest.jl|SolarPositions.jl|
|---|----|
|136.2132244276263°, 55.125029844527624°| 136.1908215897601°, 55.13208390809107°|
|160.39360206459932°, 59.962391217625665°| 160.3753655770986°, 59.974081481305134°|
|188.4054374499555°, 60.865176055506254°| 188.3992597996431°, 60.87918930278924°|
|214.62510861538667°, 57.48067314589743°| 214.62987222053295°, 57.493462259959394°|
|235.5173328800053°, 50.98308112911184°| 235.5258846451899°, 50.992647293443966°|
|251.76525349517195°, 42.78426540944287°| 251.77304757136397°, 42.790197455865076°|

Having said that, Almagest.jl's routines are within 1° of the modern package, and probably sufficient for casual use.


