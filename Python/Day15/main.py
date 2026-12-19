"""使用 turtle 的两种方式绘制正八边形，运行后关闭窗口即可退出。"""

import math
import turtle


def draw_with_loop(pen: turtle.Turtle, side: float) -> None:
    """方法一：重复画边，每次左转外角 360° / 8 = 45°。"""
    for _ in range(8):
        pen.forward(side)
        pen.left(45)


def draw_with_circle(pen: turtle.Turtle, side: float) -> None:
    """方法二：用 circle 的 steps 参数绘制圆内接正八边形。"""
    # 正八边形的边长 = 2 × 外接圆半径 × sin(π / 8)。
    radius = side / (2 * math.sin(math.pi / 8))
    pen.circle(radius, steps=8)


def move_to(pen: turtle.Turtle, x: float, y: float) -> None:
    """抬笔移动，避免两个图形之间出现连线。"""
    pen.penup()
    pen.goto(x, y)
    pen.setheading(0)
    pen.pendown()


def main() -> None:
    screen = turtle.Screen()
    screen.title("两种方式绘制正八边形")
    screen.setup(width=900, height=500)
    screen.bgcolor("white")

    pen = turtle.Turtle()
    pen.pensize(3)
    pen.speed(5)
    side = 100

    # 第一幅图的底边水平，从底边左端开始绘制。
    apothem = side / (2 * math.tan(math.pi / 8))
    pen.color("royalblue")
    move_to(pen, -210 - side / 2, -apothem)
    draw_with_loop(pen, side)
    move_to(pen, -210, 165)
    pen.write("方法一：循环画边，左转 45°", align="center", font=("Microsoft YaHei", 14, "normal"))

    # circle 从外接圆的最低点开始，两幅图的边长相同。
    radius = side / (2 * math.sin(math.pi / 8))
    pen.color("darkorange")
    move_to(pen, 210, -radius)
    draw_with_circle(pen, side)
    move_to(pen, 210, 165)
    pen.write("方法二：circle(..., steps=8)", align="center", font=("Microsoft YaHei", 14, "normal"))

    pen.hideturtle()
    screen.mainloop()


if __name__ == "__main__":
    main()
