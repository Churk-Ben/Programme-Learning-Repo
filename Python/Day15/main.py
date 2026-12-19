"""使用 turtle 的两种方式绘制正八边形，运行后关闭窗口即可退出。"""

import math
import turtle


def draw_with_loop(pen: turtle.Turtle, side: float) -> None:
    for _ in range(8):
        pen.forward(side)
        pen.left(45)


def draw_with_circle(pen: turtle.Turtle, side: float) -> None:
    radius = side / (2 * math.sin(math.pi / 8))
    pen.circle(radius, steps=8)


def move_to(pen: turtle.Turtle, x: float, y: float) -> None:
    pen.penup()
    pen.goto(x, y)
    pen.setheading(0)
    pen.pendown()


def main() -> None:
    screen = turtle.Screen()
    screen.setup(width=900, height=500)
    screen.bgcolor("white")

    pen = turtle.Turtle()
    pen.pensize(3)
    pen.speed(5)
    side = 100

    # 1
    apothem = side / (2 * math.tan(math.pi / 8))
    pen.color("blue")
    move_to(pen, -210 - side / 2, -apothem)
    draw_with_loop(pen, side)
    move_to(pen, -210, 165)

    # 2
    radius = side / (2 * math.sin(math.pi / 8))
    pen.color("orange")
    move_to(pen, 210, -radius)
    draw_with_circle(pen, side)
    move_to(pen, 210, 165)

    pen.hideturtle()
    screen.mainloop()


if __name__ == "__main__":
    main()
