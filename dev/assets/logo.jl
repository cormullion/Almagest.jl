using Luxor, Colors, Almagest, Thebes

# for buildng a sphere
struct Facet
    points::Array{Point3D, 1}
    color::Int64
end

col = HSL(48, 1, 0.71)

sun_image =  dirname(dirname(pathof(Almagest))) * "/docs/src/assets/sun-watercolour.png"

"""
    gear(pos, radius, teeth; action = :fill)

To mesh two gears, match the tooth size: choose radii such that r1/n1 == r2/n2, for
example 16 teeth at radius 80 (=5) and 10 teeth at radius 50 (50/10). Set
the centre distance to r1 + r2. Rotate the second gear. Gear
1 has a gap pointing along +x, towards gear 2. Gear 2 needs
a tooth pointing back along −x, so rotate it by π - π/n2.
This works for both odd and even tooth counts.

To animate them turning, rotate gear 1 by θ and gear 2 by π - π/n2 - θ * n1/n2. 
The speeds are inversely proportional to the tooth counts and the 
directions are opposite.

The straight-sided teeth are a simplification, not true
involute profiles, so they mesh convincingly in a drawing
but aren't exact conjugate gears. If you want more or less
play, widen or narrow the tip fractions (0.37/0.63) and base
fractions (0.17/0.83).
"""
function gear(
        pos, radius, teeth; action = :fill,
        rotation = 0
    )
    return @layer begin
        translate(pos)
        rotate(rotation)
        m = 2radius / teeth       # tooth size; must match between meshing gears
        rtip = radius + m            # tips stand m above the pitch circle
        rroot = radius - 1.5m        # roots sit below it (gives clearance)
        step = 2π / teeth
        newpath()
        for i in 1:teeth
            for (f, r) in ((0.2, rroot), (0.45, rtip), (0.55, rtip), (0.8, rroot))
                a = (i + f) * step
                p = Point(r * cos(a), r * sin(a))
                (i == 0 && f == 0.17) ? move(p) : line(p)
            end
        end
        closepath()
        do_action(action)
    end
end

function squarefacet(r, ϕ, θ, delta)
    # ϕ is longitude, 0 is +x, π is -x
    # θ is latitude, 0 is North Pole, π is South Pole
    facet = Point3D[]
    pt3D = sphericaltocartesian(r, min(2π + delta / 2, ϕ + delta / 2), max(0 - delta / 2, θ - delta / 2))
    push!(facet, pt3D)
    pt3D = sphericaltocartesian(r, max(0 - delta / 2, ϕ - delta / 2), max(0 - delta / 2, θ - delta / 2))
    push!(facet, pt3D)
    pt3D = sphericaltocartesian(r, max(0 - delta / 2, ϕ - delta / 2), min(2π + delta / 2, θ + delta / 2))
    push!(facet, pt3D)
    pt3D = sphericaltocartesian(r, min(2π + delta / 2, ϕ + delta / 2), min(2π + delta / 2, θ + delta / 2))
    push!(facet, pt3D)
    # return a set of 3D points
    return facet
end

function drawsphere(eyepos)
    facets = Facet[]
    steplong = 2π / 60
    steplat = 2π / 60
    #size = minimum((steplong, steplat)) / 3 #round
    #size = minimum((steplong, steplat)) / 1.4 #square
    size = 2π / 60
    col = 1
    for ϕ in 0:steplong:(2π - steplong) # longitude
        for θ in (0 + steplat):steplat:(π - steplat) # latitude
            push!(facets, Facet(squarefacet(200, ϕ, θ, size), col))
            col += 1
        end
    end
    sort!(facets, lt = (f1, f2) -> distance(f1.points[1], eyepoint()) > distance(f2.points[1], eyepoint()))
    for sf in facets
        pin(
            sf.points, gfunction = (p3, p2) -> begin
                @layer begin
                    sn = surfacenormal(p3)
                    ang = anglebetweenvectors(sn, eyepoint())
                    if ang < π
                        #poly(p2, :fill, close = true)
                        poly(p2, :stroke, close = true)
                    end
                end
            end
        )
    end
    return
end

function whiten(col::Colorant, f = 0.5)
    hsl = convert(HSL, col)
    h, s, l = hsl.h, hsl.s, hsl.l
    return convert(RGB, HSL(h, s, f))
end

function drawball(
        cpos, radius, col::Colorant;
        fromlum = 0.2,
        tolum = 0.9
    )
    gsave()
    for i in radius:-1:1
        sethue(whiten(col, rescale(i, radius, 1, fromlum, tolum)))
        offset = rescale(i, radius, 0.5, 0, -radius / 2)
        circle(cpos + (offset, offset / 2), i, :fill)
    end
    return grestore()
end

function rim(pos, radius, steps)
    K = steps
    return @layer begin
        translate(pos)
        circlepath(O, radius, reversepath = false, :path)
        move(polar(radius, 0))
        for θ in range(0, 2π - 2π / K, length = K)
            @layer begin
                spoint = polar(radius - 15, θ)
                epoint = polar(radius - 15, θ + 2π / K)
                translate(midpoint(spoint, epoint))
                rotate(slope(spoint, epoint))
                arc(O, 12, π, 0, :path)
            end
        end
        closepath()
        fillpath()
    end
end

println("\n\n")
function main()
    Drawing(600, 600, dirname(dirname(pathof(Almagest))) * "/docs/src/assets/logo.png")
    origin()
    helloworld()
    sethue("black")
    circle(O, 280, :clip)
    paint()
    sethue(col)

    rim(O, 280, 60)
    circle(O, 280, :stroke)
    eyepoint(100, 100, 1)
    perspective(100)
    setline(1.3)
    drawsphere(eyepoint())

    clipreset()

    colors = [Luxor.julia_red, Luxor.julia_green, Luxor.julia_purple, Luxor.julia_blue]
    sizes = [62, 45, 62]
    # make positions
    m = 3
    setline(2)
    #smaller m gives more, finer teeth
    pts = ngon(O + (0, 60), 110, 3, π / 6, vertices = true)
    d = floor(distance(pts[1], pts[2])/2) - 20
    pts[2] = pts[2] + (0, 80)
    @layer begin
        sethue(col)
        gear(
            pts[1], # center
            d ,     # radius
            d / m,  # nteeth
            action = :fillpreserve,
            rotation = 0
        )
        sethue("black")
        strokepath()


        sethue(col)
        gear(
            pts[2],
            d/1.3,
            (d/1.3) / m,
            action = :fillpreserve,
            rotation = π - π/( (d/1.3) / m)
        )
        sethue("black")
        strokepath()

        sethue(col)

        gear(
            pts[3],
            d ,
            d / m,
            action = :fillpreserve,
            rotation = -π/( (d / m))
        )
        sethue("black")
        strokepath()

        for i in eachindex(pts)
            sethue(colors[i])
            drawball(pts[i], sizes[i], getcolor())
        end
    end


    @layer begin
        img = readpng(sun_image)
        scale(0.9)
        translate(O + (0, -160))
        sethue(col)
        circle(O, 100, :fill)
        placeimage(img, O, centered=true, 0.7)
    end
    finish()
    return preview()
end

main()
