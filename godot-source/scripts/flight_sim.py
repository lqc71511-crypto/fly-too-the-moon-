"""Offline numerical check for the flight model in scripts/game.gd.
Run with: python3 scripts/flight_sim.py
World units are metres; integration uses the game's 1 ms velocity-first step.
"""
import math

DT = 0.001
FLOOR = -12.0
ANGLE = math.radians(48.0)
AIR_DRAG = 0.0013 * 0.9
HIGH_DRAG = 0.00022 * 0.9
WATER_DRAG = 0.006 * 0.9


def flight(launch_level=1, boost_times=(), charge=0.80):
    sweet = 1.0 - abs(charge - 0.80) * 0.28
    speed = (34.4 + 95.0 * charge) * 1.05 * (1.0 + 0.12 * (launch_level - 1)) * sweet
    x, y = 0.0, FLOOR
    vx, vy = speed * math.cos(ANGLE), speed * math.sin(ANGLE)
    t = peak = distance = 0.0
    next_boost = 0
    bounces = 0
    settled_since = None
    while t < 90.0:
        if next_boost < len(boost_times) and t >= boost_times[next_boost]:
            norm = math.hypot(vx, vy)
            if norm:
                vx += 24.0 * vx / norm
                vy += 24.0 * vy / norm
            next_boost += 1
        gravity = 16.0 if y < 0 else (2.1 if y >= 900 else 9.8)
        drag = WATER_DRAG if y < 0 else (HIGH_DRAG if y >= 900 else AIR_DRAG)
        vy -= gravity * DT
        norm = math.hypot(vx, vy)
        if norm:
            vx -= vx * norm * drag * DT
            vy -= vy * norm * drag * DT
        x += vx * DT
        y += vy * DT
        t += DT
        peak = max(peak, y)
        distance = max(distance, x)
        if y <= FLOOR and vy < 0:
            y = FLOOR
            if bounces == 0 and abs(vy) > 3.5:
                vy = abs(vy) * 0.28
                vx *= 0.78
                bounces += 1
            else:
                vy = 0.0
                vx *= math.exp(-2.5 * DT)
                if settled_since is None:
                    settled_since = t
                if t - settled_since > 0.38:
                    return t, distance, peak, speed
        elif settled_since is not None:
            settled_since = None
    raise RuntimeError("flight did not settle")


def water_crossing_time(upward=True):
    y, vy, t = (FLOOR, 25.0, 0.0) if upward else (0.0, -25.0, 0.0)
    while (y < 0.0 if upward else y > FLOOR) and t < 5.0:
        vy -= 16.0 * DT
        speed = abs(vy)
        vy -= math.copysign(speed * speed * WATER_DRAG * DT, vy)
        y += vy * DT
        t += DT
    return t


if __name__ == "__main__":
    cases = [
        ("默认 Lv1，无助推", flight()),
        ("默认 Lv1，3 次助推（1/2/3 秒）", flight(boost_times=(1.0, 2.0, 3.0))),
        ("升级 Lv22，3 次助推", flight(launch_level=22, boost_times=(1.0, 2.0, 3.0))),
    ]
    print("场景 | 总时长(s) | 距离(m) | 峰值(m) | 初速(m/s)")
    for name, (duration, distance, peak, speed) in cases:
        print(f"{name} | {duration:.2f} | {distance:.1f} | {peak:.1f} | {speed:.1f}")
    print(f"海底至海面水下段（初速25m/s向上）: {water_crossing_time():.2f}s")
    print(f"海面至海底水下段（初速25m/s向下）: {water_crossing_time(False):.2f}s")
