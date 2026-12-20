using Test, Almagest

@testset "coordinates" begin

    @testset "ecliptic <-> equatorial" begin
        # Meeus example 13.a: Pollux, ε = 23.4392911°
        eps = deg2rad(23.4392911)
        ra, dec = ecl_to_equ(deg2rad(113.21563), deg2rad(6.68417), eps)
        @test rad2deg(ra) ≈ (7 + 45 / 60 + 18.946 / 3600) * 15 atol = 1.0e-5
        @test rad2deg(dec) ≈ dms_to_d(28, 1, 34.26) atol = 1.0e-5

        # Round trip over the whole sphere, including negative latitudes.
        for L in deg2rad.(0:30:330), B in deg2rad.(-80:20:80)
            ra, dec = ecl_to_equ(L, B, eps)
            L2, B2 = equ_to_ecl(ra, dec, eps)
            @test angdist(L2, L) < 1.0e-10
            @test B2 ≈ B atol = 1.0e-10
        end

        L, B = equ_to_ecl(deg2rad(200), deg2rad(-30), eps)
        @test B < 0
        @test 0 <= L < 2pi
    end

    @testset "equ_to_horiz" begin
        saved = get_latitude()
        try
            set_latitude(deg2rad(52))

            # Meridian transit: altitude = 90° - |φ - δ|, due south
            az, alt = equ_to_horiz(0.0, deg2rad(20))
            @test rad2deg(alt) ≈ 90.0 - (52 - 20) atol = 1.0e-9
            @test angdist(az, pi) < 1.0e-9

            # Equator, dec 0: rises due east, sets due west
            set_latitude(0.0)
            az, alt = equ_to_horiz(-pi / 2, 0.0)
            @test alt ≈ 0 atol = 1.0e-12
            @test az ≈ pi / 2 atol = 1.0e-9
            az, alt = equ_to_horiz(pi / 2, 0.0)
            @test alt ≈ 0 atol = 1.0e-12
            @test az ≈ 3pi / 2 atol = 1.0e-9

            # Altitude never exceeds 90° and is symmetric in hour angle
            set_latitude(deg2rad(40))
            for H in range(-pi, pi, length = 25), dec in deg2rad.(-60:30:60)
                a1 = equ_to_horiz(H, dec)[2]
                a2 = equ_to_horiz(-H, dec)[2]
                @test abs(a1) <= pi / 2
                @test a1 ≈ a2 atol = 1.0e-12
            end
        finally
            set_latitude(saved)
        end
    end

    @testset "geographical_to_geocentric_lat" begin
        # Meeus example 11.a: Palomar, φ = 33°21'22", H = 1706 m
        _, rsin, rcos = geographical_to_geocentric_lat(deg2rad(dms_to_d(33, 21, 22)), 1706)
        @test rsin ≈ 0.546861 atol = 1.0e-5
        @test rcos ≈ 0.836339 atol = 1.0e-5

        phi1, rsin, rcos = geographical_to_geocentric_lat(0.0, 0)
        @test phi1 == 0.0
        @test rcos ≈ 1.0
        _, rsin, _ = geographical_to_geocentric_lat(pi / 2, 0)
        @test rsin ≈ earth_pol_to_equ_radius atol = 1.0e-6
    end

    @testset "geodesic_distance" begin
        # Meeus example 11.b: Paris to Washington = 6181.63 km
        paris = (deg2rad(dms_to_d(2, 20, 14)), deg2rad(dms_to_d(48, 50, 11)))
        wash = (deg2rad(-dms_to_d(77, 3, 56)), deg2rad(dms_to_d(38, 55, 17)))
        @test geodesic_distance(paris..., wash...) ≈ 6181.63 atol = 0.1
        # Degenerate input: S = 0 gives omega = 0 and R = 0/0 = NaN today.
        @test geodesic_distance(paris..., paris...) ≈ 0.0 atol = 1.0e-6
        # Symmetry
        @test geodesic_distance(paris..., wash...) ≈ geodesic_distance(wash..., paris...)
    end

    @testset "geocentric_to_topocentric" begin
        # Right ascension is in RADIANS in, radians out
        jd = 2451545.0
        L = deg2rad(10.0)
        gst = Almagest.apparent_sidereal_time_greenwich(jd)
        dec0 = deg2rad(20.0)
        d = 0.0025          # AU, close enough for a large parallax

        # On the meridian (hour angle 0) there is no shift in RA.
        ra0 = mod2pi(gst + L)
        ra, dec = geocentric_to_topocentric(deg2rad(50.0), 0, L, ra0, dec0, d, jd)
        @test angdist(ra, ra0) < 1.0e-10
        # parallax lowers the declination here
        @test dec < dec0
        # West of the meridian (hour angle +90°) the object shifts west: RA decreases.
        ra0 = mod2pi(gst + L - pi / 2)
        ra, dec = geocentric_to_topocentric(deg2rad(50.0), 0, L, ra0, dec0, d, jd)
        @test rem2pi(ra - ra0, RoundNearest) < 0

        # Very distant object: parallax vanishes.
        ra, dec = geocentric_to_topocentric(deg2rad(50.0), 0, L, ra0, dec0, 1.0e6, jd)
        @test angdist(ra, ra0) < 1.0e-8
        @test dec ≈ dec0 atol = 1.0e-8
    end

    @testset "heliocentric" begin
        x, y, z = heliocentric_xyz(datetime2julian(Dates.DateTime(2027, 1, 1, 0, 0, 0)), "Mercury")
        @test x ≈ 0.07161176896881327 atol = 1.0e-8
        @test y ≈ -0.4508530189602113  atol = 1.0e-8
        @test z ≈ -0.043206476720555304 atol = 1.0e-8

        x, y, z = heliocentric_xyz(datetime2julian(Dates.DateTime(2027, 1, 1, 0, 0, 0)), "Venus")
        @test x ≈ -0.5642890028508042 atol = 1.0e-8
        @test y ≈ 0.4431459150790787  atol = 1.0e-8
        @test z ≈ 0.03855572653964609 atol = 1.0e-8

        x, y, z = heliocentric_xyz(datetime2julian(Dates.DateTime(2027, 1, 1, 0, 0, 0)), "Earth")
        @test x ≈ -0.17620261285597208 atol = 1.0e-8
        @test y ≈ 0.9674279182635309  atol = 1.0e-8
        @test z ≈ 1.4064725164619536e-6 atol = 1.0e-8

        x, y, z = heliocentric_xyz(datetime2julian(Dates.DateTime(2027, 1, 1, 0, 0, 0)), "Mars")
        @test x ≈ -1.0328360617508665 atol = 1.0e-8
        @test y ≈ 1.2814435403354443  atol = 1.0e-8
        @test z ≈ 0.052186937719997044 atol = 1.0e-8

        x, y, z = heliocentric_xyz(datetime2julian(Dates.DateTime(2027, 1, 1, 0, 0, 0)), "Jupiter")
        @test x ≈ -4.0145754849772555 atol = 1.0e-8
        @test y ≈ 3.513987084527885  atol = 1.0e-8
        @test z ≈ 0.07478966697944726 atol = 1.0e-8

        x, y, z = heliocentric_xyz(datetime2julian(Dates.DateTime(2027, 1, 1, 0, 0, 0)), "Saturn")
        @test x ≈ 9.105601695420221 atol = 1.0e-8
        @test y ≈ 2.3266626626216005  atol = 1.0e-8
        @test z ≈ -0.40234829680710293 atol = 1.0e-8

        x, y, z = heliocentric_xyz(datetime2julian(Dates.DateTime(2027, 1, 1, 0, 0, 0)), "Uranus")
        @test x ≈ 8.489906796799245 atol = 1.0e-8
        @test y ≈ 17.470937334705383  atol = 1.0e-8
        @test z ≈ -0.045779092498216795 atol = 1.0e-8

        x, y, z = heliocentric_xyz(datetime2julian(Dates.DateTime(2027, 1, 1, 0, 0, 0)), "Neptune")
        @test x ≈ 29.808722168081363 atol = 1.0e-8
        @test y ≈ 1.8665607510852198  atol = 1.0e-8
        @test z ≈ -0.7213244887073484 atol = 1.0e-8
    end

end
