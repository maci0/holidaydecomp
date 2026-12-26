"""Start an installed Holiday Island edition with its own media and settings."""

from __future__ import annotations

import ctypes
import ctypes.util
import subprocess
import sys
import tkinter as tk
from pathlib import Path
from tkinter import filedialog, font, messagebox, ttk


if __package__:
    from . import launch
else:
    import launch


# docs/brand.md names these colours.
INK = "#05202b"
DEEP = "#0b3a4c"
LAGOON = "#12b5b0"
LAGOON_DEEP = "#0a6e74"
SUN = "#ffbf3c"
CORAL = "#ff6b4a"
SAND = "#fff1d2"
SAND_DEEP = "#f3e4c2"
FOAM = "#ffffff"
MUTED = "#3d5662"
HERE = Path(__file__).resolve().parent
FONTS = (HERE / "SANS.TTF", HERE / "SANSBOLD.TTF", HERE / "LABEL.TTF", HERE / "POSTER.TTF",
         HERE.parent / "assets/brand/fonts/BarlowCondensed-SemiBold.ttf",
         HERE.parent / "assets/brand/fonts/BarlowCondensed-ExtraBold.ttf")


def load_fonts() -> None:
    """Offer the repository's fonts to this process. Without them the window uses the system's."""
    try:
        if sys.platform == "win32":
            for file in FONTS:
                if file.exists():
                    ctypes.windll.gdi32.AddFontResourceExW(str(file), 0x10, 0)
        elif library := ctypes.util.find_library("fontconfig"):
            for file in FONTS:
                if file.exists():
                    ctypes.CDLL(library).FcConfigAppFontAddFile(None, bytes(file))
    except (OSError, AttributeError):
        pass


class Launcher:
    def __init__(self, root: tk.Tk):
        self.root = root
        self.overrides: dict[str, Path] = {}
        variant, pack = launch.default_profile(launch.PLAY_ROOT)
        self.version = tk.StringVar(root, launch.version_for(variant))
        self.assets = tk.StringVar(root, pack)
        self.original_text = tk.BooleanVar(root, False)
        self.language_preference = next(iter(launch.LANGUAGES))
        self.language = tk.StringVar(root, self.language_preference)
        self.size = tk.StringVar(root, launch.SIZES[0])
        self.scale = tk.StringVar(root, launch.DEFAULT_SCALE)
        self.map_scale = tk.StringVar(root, launch.DEFAULT_MAP_SCALE)
        self.fixes = tk.BooleanVar(root, True)
        self.skip_intro = tk.BooleanVar(root, False)
        self.use_wine8 = tk.BooleanVar(root, False)
        self.play_mode = tk.StringVar(root, launch.SOLO)
        self.host_address = tk.StringVar(root)
        self.directory = tk.StringVar(root)
        self.asset_hint = tk.StringVar(root)
        self.status = tk.StringVar(root)

        root.title("Holiday Island Launcher")
        root.configure(background=SAND)
        root.resizable(False, False)
        self.configure_style()

        self.icon = tk.PhotoImage(file=HERE / "icon.png").subsample(4)
        root.iconphoto(True, self.icon)
        self.banner = tk.PhotoImage(file=HERE / "banner.png")
        banner_w, banner_h = self.banner.width(), self.banner.height()
        hero = tk.Canvas(root, width=banner_w, height=banner_h + 12,
                         bd=0, highlightthickness=0, background=SAND)
        hero.pack(fill="x")
        hero.create_image(0, 0, anchor="nw", image=self.banner)
        hero.create_rectangle(0, banner_h, banner_w, banner_h + 2, fill=INK, width=0)
        hero.create_rectangle(0, banner_h + 2, banner_w, banner_h + 10, fill=LAGOON, width=0)
        hero.create_rectangle(0, banner_h + 10, banner_w, banner_h + 12, fill=INK, width=0)

        body = ttk.Frame(root, padding=(32, 13, 32, 13))
        body.pack(fill="x")
        version_header = ttk.Frame(body)
        version_header.pack(fill="x")
        ttk.Label(version_header, text="Game version", style="Heading.TLabel").pack(side="left")
        ttk.Label(version_header, text="32-bit builds are experimental", style="Muted.TLabel").pack(side="right")
        self.choices(body, launch.VERSIONS, self.version)
        asset_header = ttk.Frame(body)
        asset_header.pack(fill="x", pady=(11, 0))
        ttk.Label(asset_header, text="Asset pack", style="Heading.TLabel").pack(side="left")
        self.original_text_choice = ttk.Checkbutton(asset_header, text="Original text", variable=self.original_text)
        self.original_text_choice.pack(side="right")
        self.asset_choices = self.choices(body, launch.ASSETS, self.assets)
        ttk.Label(body, textvariable=self.asset_hint, style="Muted.TLabel").pack(anchor="w", pady=(6, 0))

        ttk.Label(body, text="Installation folder", style="Heading.TLabel").pack(anchor="w", pady=(9, 0))
        location = ttk.Frame(body)
        location.pack(fill="x", pady=(6, 0))
        ttk.Entry(location, textvariable=self.directory, state="readonly").pack(side="left", fill="x", expand=True)
        ttk.Button(location, text="Browse…", command=self.browse).pack(side="left", padx=(7, 0))
        self.reset = ttk.Button(location, text="Reset", command=self.reset_directory)
        self.reset.pack(side="left", padx=(7, 0))

        ttk.Separator(body).pack(fill="x", pady=(14, 9))
        options = ttk.Frame(body)
        options.pack(fill="x")
        self.language_choice = self.option(options, 0, "Language", self.language, tuple(launch.LANGUAGES))
        self.size_choice = self.option(options, 1, "Window size", self.size, launch.SIZES, editable=True)
        self.size_choice.configure(height=len(launch.SIZES))
        self.scale_choice = self.option(options, 2, "Interface scale", self.scale, launch.SCALES)
        self.map_scale_choice = self.option(options, 3, "Map scale", self.map_scale, launch.SCALES)

        switches = ttk.Frame(body)
        switches.pack(fill="x", pady=(13, 0))
        self.fixes_choice = ttk.Checkbutton(switches, text="Terrain fixes", variable=self.fixes)
        self.fixes_choice.pack(side="left", padx=(0, 20))
        self.intro_choice = ttk.Checkbutton(switches, text="Skip intro", variable=self.skip_intro)
        self.wine8_choice = ttk.Checkbutton(switches, text="Wine 8 compatibility (Docker)", variable=self.use_wine8)
        self.mode_panel = ttk.Frame(switches)
        ttk.Label(self.mode_panel, text="Play mode", style="Heading.TLabel").pack(side="left", padx=(0, 8))
        self.mode_choice = ttk.Combobox(self.mode_panel, textvariable=self.play_mode, values=launch.PLAY_MODES,
                                        state="readonly", width=12, height=len(launch.PLAY_MODES))
        self.mode_choice.pack(side="right")

        self.connection_options = ttk.Frame(body)
        self.address_panel = ttk.Frame(self.connection_options)
        ttk.Label(self.address_panel, text="Host IPv4 address", style="Heading.TLabel").pack(side="left", padx=(0, 8))
        self.address_entry = ttk.Entry(self.address_panel, textvariable=self.host_address, width=18)
        self.address_entry.pack(side="left")
        self.connection_hint = ttk.Label(self.connection_options, style="Muted.TLabel")
        self.connection_hint.pack(side="right")

        # The paper above ends in a perforation; the strip below carries the one action.
        edge = tk.Canvas(root, width=banner_w, height=8, bd=0, highlightthickness=0, background=SAND)
        for x in range(8, banner_w, 16):
            edge.create_oval(x - 4, 3, x + 4, 11, fill=INK, outline=INK)
        edge.pack(fill="x")
        footer = ttk.Frame(root, padding=(32, 12, 32, 14), style="Footer.TFrame")
        footer.pack(fill="x")
        self.status_label = ttk.Label(footer, textvariable=self.status, style="Status.TLabel", anchor="w")
        self.status_label.pack(side="left")
        self.play_button = ttk.Button(footer, text="Play Holiday Island", command=self.play, style="Play.TButton")
        self.play_button.pack(side="right")

        self.language_choice.bind("<<ComboboxSelected>>", self.save_language)
        self.version.trace_add("write", self.refresh)
        self.assets.trace_add("write", self.refresh)
        self.original_text.trace_add("write", self.refresh)
        self.play_mode.trace_add("write", self.refresh)
        root.bind("<FocusIn>", self.update_status)
        self.refresh()

    def configure_style(self) -> None:
        installed = set(font.families(self.root))

        def first(*families: str) -> str:
            return next((family for family in families if family in installed), "TkDefaultFont")

        self.family = first("IBM Plex Sans", "Holiday Sans", "Segoe UI", "DejaVu Sans")
        # Without Barlow, headings are bold and two points smaller, because every other face is wider.
        condensed = first("Barlow Condensed SemiBold", "Barlow Condensed")
        heading = (condensed, 14) if condensed != "TkDefaultFont" else (self.family, 11, "bold")
        button_font = (condensed, 13) if condensed != "TkDefaultFont" else (self.family, 10, "bold")
        display = first("Barlow Condensed ExtraBold", "Barlow Condensed")
        action = (display, 20) if display != "TkDefaultFont" else (self.family, 14, "bold")
        for name in ("TkDefaultFont", "TkTextFont"):
            font.nametofont(name, self.root).configure(family=self.family, size=10)
        style = ttk.Style(self.root)
        style.theme_use("clam")
        style.configure(".", background=SAND, foreground=INK, font=(self.family, 10), bordercolor=INK,
                        lightcolor=INK, darkcolor=INK, focuscolor=INK)
        style.map(".", foreground=[("disabled", MUTED)])
        style.configure("Heading.TLabel", font=heading, foreground=INK)
        style.configure("Muted.TLabel", foreground=MUTED)
        style.configure("TSeparator", background=INK)
        for name in ("TEntry", "TCombobox"):
            style.configure(name, padding=7, fieldbackground=FOAM, background=FOAM, insertcolor=INK, arrowcolor=INK,
                            arrowsize=14, bordercolor=INK, lightcolor=FOAM, darkcolor=FOAM)
            style.map(name, foreground=[("disabled", MUTED), ("!disabled", INK)],
                      fieldbackground=[("disabled", SAND_DEEP), ("readonly", FOAM)],
                      background=[("disabled", SAND_DEEP), ("active", SUN)], arrowcolor=[("disabled", MUTED)],
                      bordercolor=[("disabled", MUTED), ("focus", INK)],
                      lightcolor=[("disabled", SAND_DEEP), ("focus", INK)],
                      darkcolor=[("disabled", SAND_DEEP), ("focus", INK)],
                      selectbackground=[("!disabled", SUN)], selectforeground=[("!disabled", INK)])
        self.root.option_add("*TCombobox*Listbox.background", FOAM)
        self.root.option_add("*TCombobox*Listbox.foreground", INK)
        self.root.option_add("*TCombobox*Listbox.selectBackground", SUN)
        self.root.option_add("*TCombobox*Listbox.selectForeground", INK)
        self.root.option_add("*TCombobox*Listbox.font", (self.family, 10))
        style.configure("TButton", background=FOAM, foreground=INK, padding=(14, 6), relief="solid",
                        borderwidth=2, bordercolor=INK, font=button_font)
        style.map("TButton", background=[("disabled", SAND_DEEP), ("pressed", INK), ("active", SUN)],
                  foreground=[("disabled", MUTED), ("pressed", FOAM)],
                  bordercolor=[("disabled", MUTED), ("focus", INK)])
        style.layout("Choice.TRadiobutton", style.layout("Toolbutton"))
        style.configure("Choice.TRadiobutton", background=FOAM, foreground=INK, padding=(12, 4), relief="solid",
                        borderwidth=2, bordercolor=INK, font=heading, anchor="center")
        style.map("Choice.TRadiobutton", foreground=[("disabled", MUTED), ("selected", INK)],
                  background=[("disabled", SAND_DEEP), ("selected", SUN), ("active", SAND)],
                  bordercolor=[("disabled", MUTED), ("focus", INK), ("selected", INK)])
        style.configure("TCheckbutton", background=SAND, foreground=INK,
                        indicatorbackground=FOAM, indicatorforeground=INK, indicatorsize=14,
                        indicatormargin=(0, 0, 8, 0), upperbordercolor=INK, lowerbordercolor=INK)
        style.map("TCheckbutton", background=[("disabled", SAND), ("active", SAND)],
                  foreground=[("disabled", MUTED)],
                  indicatorbackground=[("disabled", SAND_DEEP), ("selected", SUN), ("active", SAND)])
        style.configure("Footer.TFrame", background=SAND)
        style.configure("Status.TLabel", background=SAND, foreground=MUTED, font=(self.family, 9, "bold"))
        style.configure("Ready.TLabel", background=SAND, foreground=LAGOON_DEEP, font=(self.family, 9, "bold"))
        style.configure("Play.TButton", background=CORAL, foreground=INK, padding=(26, 4), relief="solid",
                        borderwidth=2, bordercolor=INK, font=action, focuscolor=INK)
        style.map("Play.TButton", background=[("disabled", SAND_DEEP), ("pressed", INK), ("active", SUN)],
                  foreground=[("disabled", MUTED), ("pressed", FOAM)],
                  bordercolor=[("disabled", MUTED), ("focus", INK)])

    def choices(self, parent: ttk.Frame, labels: dict[str, str], variable: tk.StringVar) -> dict[str, ttk.Radiobutton]:
        row = ttk.Frame(parent)
        row.pack(fill="x", pady=(4, 0))
        buttons = {}
        for column, (key, label) in enumerate(labels.items()):
            row.columnconfigure(column, weight=1, uniform="choices")
            button = ttk.Radiobutton(row, text=label, value=key, variable=variable, style="Choice.TRadiobutton")
            button.grid(row=0, column=column, padx=(0 if column == 0 else 7, 0), sticky="ew")
            buttons[key] = button
        return buttons

    def option(self, parent: ttk.Frame, column: int, label: str, variable: tk.StringVar,
               values: tuple[str, ...], *, editable: bool = False) -> ttk.Combobox:
        parent.columnconfigure(column, weight=1, uniform="options")
        gutter = (0 if column == 0 else 12, 0)
        ttk.Label(parent, text=label, style="Heading.TLabel").grid(row=0, column=column, padx=gutter, sticky="w")
        choice = ttk.Combobox(parent, values=values, textvariable=variable, width=16,
                              state="normal" if editable else "readonly")
        choice.grid(row=1, column=column, padx=gutter, pady=(6, 0), sticky="ew")
        return choice

    def save_language(self, _event: tk.Event[tk.Misc]) -> None:
        self.language_preference = self.language.get()
        self.refresh()

    @property
    def variant(self) -> str:
        return launch.variant_for(self.version.get(), self.language.get())

    @property
    def mode(self) -> str:
        return self.play_mode.get() if self.version.get() == "plus" else launch.SOLO

    @property
    def profile(self) -> str:
        return launch.installation_name(self.variant, self.assets.get(), self.original_text.get())

    def installation(self, profile: str | None = None) -> Path:
        if profile is None:
            override = self.overrides.get(self.profile)
            if override is not None:
                return override
            return launch.find_installation(launch.PLAY_ROOT, self.variant, self.assets.get(), self.original_text.get())
        return self.overrides.get(profile, launch.PLAY_ROOT / profile)

    def installed_classic_language(self, variants: dict[str, str]) -> str:
        for language, variant in variants.items():
            profile = launch.installation_name(variant, self.assets.get(), self.original_text.get())
            try:
                if launch.find_executable(self.installation(profile), launch.BUILDS[variant]):
                    return language
            except OSError:
                continue
        return next(iter(variants))

    def refresh(self, *_args: str) -> None:
        version = self.version.get()
        classic = launch.CLASSIC_VARIANTS.get(version)
        if self.assets.get() == "rgb" and classic:
            self.assets.set("free")
            return
        language = self.language_preference
        if classic and language not in classic:
            language = self.installed_classic_language(classic)
        mode = self.mode
        joining = mode == launch.JOIN_LAN
        self.language.set(language)
        self.language_choice.configure(values=tuple(classic or launch.LANGUAGES))
        build = launch.BUILDS[self.variant]
        self.asset_choices["rgb"].configure(state="normal" if build.hd else "disabled")
        self.asset_choices["free"].configure(state="normal")
        self.original_text_choice.configure(state="disabled" if self.assets.get() == "original" else "normal")
        self.size_choice.configure(state="normal" if build.hd else "disabled")
        self.scale_choice.configure(state="readonly" if build.hd else "disabled")
        self.map_scale_choice.configure(state="readonly" if build.hd else "disabled")
        self.fixes_choice.configure(state="normal" if build.hd else "disabled")
        self.intro_choice.configure(state="normal" if build.options else "disabled")
        self.wine8_choice.configure(state="normal" if build.win16 else "disabled")
        if version == "plus":
            self.wine8_choice.pack_forget()
            self.mode_panel.pack(side="right")
        else:
            self.mode_panel.pack_forget()
            if sys.platform == "linux":
                self.wine8_choice.pack(side="right")
        if joining:
            self.intro_choice.pack_forget()
            self.address_panel.pack(side="left")
        else:
            self.intro_choice.pack(side="left")
            self.address_panel.pack_forget()
        if mode != launch.SOLO:
            self.connection_options.pack(fill="x", pady=(10, 0))
            hint = "Host approval required" if joining else "Approve the guest in game"
            self.connection_hint.configure(text=f"TCP {launch.LAN_PORT} · {hint}")
        else:
            self.connection_options.pack_forget()
        play_label = {launch.HOST_LAN: "Host LAN game", launch.JOIN_LAN: "Join LAN game"}.get(mode, "Play Holiday Island")
        self.play_button.configure(text=play_label)

        hints = {
            "free": "8-bit replacement graphics, sound and scenarios.",
            "rgb": "24-bit replacement graphics and HD interface artwork.",
            "original": "Use a prepared installation of the matching retail edition." if not build.options
            else "Use a prepared installation of one CD or both, and a language it has.",
        }
        self.asset_hint.set(hints[self.assets.get()])
        folder = self.installation()
        self.directory.set(str(folder.relative_to(launch.PLAY_ROOT.parent)) if folder.is_relative_to(launch.PLAY_ROOT) else str(folder))
        self.reset.configure(state="normal" if self.profile in self.overrides else "disabled")
        self.update_status()

    def update_status(self, _event: tk.Event[tk.Misc] | None = None) -> None:
        build = launch.BUILDS[self.variant]
        try:
            executable = launch.find_executable(self.installation(), build)
        except OSError:
            executable = None
        self.status.set(f"Found {build.executable}" if executable else f"Missing {build.executable} in this folder")
        self.status_label.configure(style="Ready.TLabel" if executable else "Status.TLabel")
        self.play_button.state(["!disabled"] if executable else ["disabled"])

    def browse(self) -> None:
        initial = self.installation()
        if not initial.is_dir():
            initial = launch.PLAY_ROOT.parent
        chosen = filedialog.askdirectory(parent=self.root, initialdir=initial, mustexist=True)
        if chosen:
            self.overrides[self.profile] = Path(chosen).resolve()
            self.refresh()

    def reset_directory(self) -> None:
        self.overrides.pop(self.profile, None)
        self.refresh()

    def play(self) -> None:
        build = launch.BUILDS[self.variant]
        use_wine8 = sys.platform == "linux" and build.win16 and self.use_wine8.get()
        try:
            executable = launch.find_executable(self.installation(), build)
            if executable is None:
                raise ValueError(f"Choose an installation folder containing {build.executable}.")
            args = launch.launch_arguments(build, self.language.get(), self.size.get(), self.scale.get(),
                                           self.fixes.get(), self.skip_intro.get(), map_scale=self.map_scale.get(),
                                           mode=self.mode, host_address=self.host_address.get())
            start = launch.start_wine8_game if use_wine8 else launch.start_game
            process = start(executable, args)
        except (ValueError, OSError, subprocess.TimeoutExpired) as error:
            detail = str(error)
            if isinstance(error, FileNotFoundError) and error.filename == "wine":
                detail = "Install Wine and make it available on PATH."
            elif isinstance(error, FileNotFoundError) and error.filename in ("docker", "xauth"):
                detail = f"Make {error.filename} available on PATH to use Docker Wine 8."
            messagebox.showerror("Could not start Holiday Island", detail, parent=self.root)
            return
        if use_wine8:
            self.play_button.state(["disabled"])
        self.check_game(process, executable.name, use_wine8)

    def check_game(self, process: subprocess.Popen[bytes], name: str, use_wine8: bool) -> None:
        code = process.poll()
        if code is None:
            self.root.after(1000, self.check_game, process, name, use_wine8)
            return
        if use_wine8:
            self.play_button.state(["!disabled"])
        if code:
            detail = f"{name} exited with code {code}."
            if use_wine8 and code == 125:
                detail = f"Docker could not start Wine 8. Check Docker access and the local {launch.WINE8_IMAGE} image."
            messagebox.showerror("Holiday Island exited", detail, parent=self.root)


if __name__ == "__main__":
    load_fonts()
    root = tk.Tk()
    Launcher(root)
    root.mainloop()
