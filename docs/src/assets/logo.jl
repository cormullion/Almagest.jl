using Luxor, Colors, Almagest, Thebes

# for buildng a sphere
struct Facet
    points::Array{Point3D, 1}
    color::Int64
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

function whiten(col::Colorant, f=0.5)
    hsl = convert(HSL, col)
    h, s, l = hsl.h, hsl.s, hsl.l
    return convert(RGB, HSL(h, s, f))
end

function drawball(cpos, radius, col::Colorant;
    fromlum=0.2,
    tolum=0.9)
    gsave()
    for i in radius:-1:1
        sethue(whiten(col, rescale(i, radius, 1, fromlum, tolum)))
        offset = rescale(i, radius, 0.5, 0, -radius/2)
        circle(cpos + (offset, offset/2), i, :fill)
    end
    grestore()
end

Drawing(600, 600, dirname(dirname(pathof(Almagest))) * "/docs/src/assets/logo.png")
origin()
helloworld()
sethue("black")
circle(O, 280, :clip)
paint()
sethue("gold")
circle(O, 280, :stroke)
eyepoint(100, 100, 1)
perspective(100)
setline(2)
drawsphere(eyepoint())

clipreset()

pts = ngon(O, 350, 4, π/4, vertices=true)
for i in 1:4
    sethue([Luxor.julia_red, Luxor.julia_purple, Luxor.julia_blue, Luxor.julia_green][i])
    drawball(pts[i], 45, getcolor())
end
finish()
preview()
