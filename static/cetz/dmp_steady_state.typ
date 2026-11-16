#import "@preview/cetz:0.3.4"
#import "lib.typ": *
#set page(width: auto, height: auto, margin: .5cm)
#show: fig-style

// Steady state and transition of the DMP model in the (u, v) plane.
//
// The curves come from the model's own equations, with the matching
// parameters of the calibration in 03-dmp.qmd (tbl-dmp-params):
//   BC: M(u, v) + sigma u = sigma, M(u, v) = chi u^eta v^(1 - eta), i.e.
//       v = (sigma (1 - u) / (chi u^eta))^(1 / (1 - eta));
//   JC: v = theta u, a ray from the origin whose slope theta is pinned down
//       by the job creation condition and does not depend on u.
// A permanent fall in zbar lowers theta from theta1 to theta2. Theta jumps at
// once, so v drops at the current u; u then rises along the new ray. The two
// values of theta are illustrative, so the figure carries no tick labels.

#let sigma = 0.034
#let chi = 0.45
#let eta = 0.72
#let theta1 = 1.0
#let theta2 = 0.5

#let bc(u) = calc.pow(sigma * (1 - u) / (chi * calc.pow(u, eta)), 1 / (1 - eta))

#let umax = 0.15
#let vmax = 0.15

// Where a JC ray meets BC.
#let steady(theta) = {
  let u = bisect(u => bc(u) - theta * u, 0.01, umax)
  (u, theta * u)
}
#let (u1, v1) = steady(theta1)
#let (u2, v2) = steady(theta2)
// Left end of the visible part of BC.
#let u-enter = bisect(u => bc(u) - vmax, 0.01, umax)

#let stroke-bc = (paint: color-base, thickness: 1pt)
#let stroke-jc = (paint: black, thickness: 0.8pt)
#let stroke-jc2 = (paint: color-accent, thickness: 0.8pt)
#let stroke-path = (paint: color-third, thickness: 1pt)

#let bc-jc(ctx, jc1-stroke) = {
  import cetz.draw: *
  draw-axes(ctx, style: "left")
  label(ctx, umax, 0, [$u$], anchor: "north-east", padding: 0.04)
  label(ctx, 0, vmax, [$v$], anchor: "north-east", padding: 0.04)
  draw-curve(ctx, bc, (u-enter, umax), stroke: stroke-bc)
  label(ctx, umax, bc(umax), [$italic("BC")$], anchor: "south-east",
    padding: 0.05)
  line((ctx.pt)(0, 0), (ctx.pt)(umax, theta1 * umax), stroke: jc1-stroke)
  label(ctx, umax, theta1 * umax, [$italic("JC")_1$], anchor: "west",
    padding: 0.03)
}

#cetz.canvas(length: 4.8cm, {
  import cetz.draw: *
  let ctx = plot-ctx(x-range: (0, umax), y-range: (0, vmax), size: (1, 1))

  // (a) The steady state at the crossing of BC and JC.
  group({
    bc-jc(ctx, stroke-jc)
    marker(ctx, u1, v1, radius: 0.016, color: black)
    label(ctx, u1, v1, [$italic("SS")_1$], anchor: "north-west",
      padding: 0.04)
    content((0.5, -0.16), [(a) Steady state], anchor: "north")
  })

  // (b) A permanent fall in zbar: JC rotates down, v jumps, u adjusts.
  group({
    set-origin((1.5, 0))
    bc-jc(ctx, (paint: gray, thickness: 0.8pt, dash: "dashed"))
    line((ctx.pt)(0, 0), (ctx.pt)(umax, theta2 * umax), stroke: stroke-jc2)
    label(ctx, umax, theta2 * umax, [$italic("JC")_2$], anchor: "west",
      padding: 0.03)
    line((ctx.pt)(u1, v1), (ctx.pt)(u1, theta2 * u1), stroke: stroke-path,
      mark: (end: ">", fill: color-third, scale: 0.6))
    line((ctx.pt)(u1, theta2 * u1), (ctx.pt)(u2, v2), stroke: stroke-path,
      mark: (end: ">", fill: color-third, scale: 0.6))
    marker(ctx, u1, v1, radius: 0.016, color: gray)
    label(ctx, u1, v1, [$italic("SS")_1$], anchor: "south-east",
      padding: 0.04)
    marker(ctx, u2, v2, radius: 0.016, color: black)
    label(ctx, u2, v2, [$italic("SS")_2$], anchor: "north-west",
      padding: 0.04)
    content((0.5, -0.16), [(b) Fall in $overline(z)$], anchor: "north")
  })

  // Not data: the curves are drawn from the model with illustrative values.
  content((2.6, -0.16), text(size: 0.8em, fill: gray)[Illustration],
    anchor: "north-east")
})
