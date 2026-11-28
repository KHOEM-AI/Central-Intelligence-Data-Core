"""__TITLE__ - Tkinter desktop app."""
import tkinter as tk
from tkinter import ttk


class App(ttk.Frame):
    def __init__(self, master: tk.Tk) -> None:
        super().__init__(master, padding=16)
        self.count = 0
        self.label = ttk.Label(self, text="Count: 0", font=("TkDefaultFont", 16))
        self.label.pack(pady=8)
        ttk.Button(self, text="Increment", command=self.increment).pack()
        self.pack(expand=True)

    def increment(self) -> None:
        self.count += 1
        self.label.config(text=f"Count: {self.count}")


def main() -> None:
    root = tk.Tk()
    root.title("__TITLE__")
    root.geometry("320x160")
    App(root)
    root.mainloop()


if __name__ == "__main__":
    main()
