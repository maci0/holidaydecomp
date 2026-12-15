"""Start an installed Holiday Island edition with its own media and settings."""

from __future__ import annotations

import subprocess
import sys
import tkinter as tk
from pathlib import Path
from tkinter import filedialog, font, messagebox, ttk


if __package__:
    from . import launch
else:
    import launch


BACKGROUND = "#10232b"
SURFACE = "#192f3a"
BORDER = "#36515b"
TEXT = "#f1f5ee"
MUTED = "#acc4c9"
ACCENT = "#8ce2c0"


class Launcher:
    def __init__(self, root: tk.Tk):
        self.root = root
        self.overrides: dict[str, Path] = {}
        variant, pack = launch.default_profile(launch.PLAY_ROOT)
        version = "hd32" if variant == "mp32" else variant
        self.version = tk.StringVar(root, "classic16" if launch.BUILDS[variant].fixed_language else version)
        self.assets = tk.StringVar(root, pack)
        self.original_text = tk.BooleanVar(root, False)
        self.language_preference = next(iter(launch.LANGUAGES))
        self.language = tk.StringVar(root, self.language_preference)
        self.size = tk.StringVar(root, launch.SIZES[0])
        self.scale = tk.StringVar(root, "1×")
        self.map_scale = tk.StringVar(root, "1×")
        self.fixes = tk.BooleanVar(root, True)
        self.skip_intro = tk.BooleanVar(root, False)
        self.use_wine8 = tk.BooleanVar(root, False)
        self.play_mode = tk.StringVar(root, launch.HOST_LAN if variant == "mp32" else launch.SOLO)
        self.host_address = tk.StringVar(root)
        self.directory = tk.StringVar(root)
        self.asset_hint = tk.StringVar(root)
        self.status = tk.StringVar(root)

        root.title("Holiday Island Launcher")
        root.configure(background=BACKGROUND)
        root.resizable(False, False)
        self.configure_style()

        self.coast = tk.PhotoImage(file=Path(__file__).with_name("coast.png"))
        hero = tk.Canvas(root, width=self.coast.width(), height=self.coast.height(),
                         bd=0, highlightthickness=0, background=BACKGROUND)
        hero.pack(fill="x")
        hero.create_image(0, 0, anchor="nw", image=self.coast)
        hero.create_line(32, 57, 62, 57, fill=ACCENT, width=3)
        hero.create_text(32, 81, anchor="w", text="GAME LAUNCHER", fill=ACCENT,
                         font=(self.family, 10, "bold"))
        hero.create_text(30, 125, anchor="w", text="Holiday Island", fill="#faf9ee",
                         font=(self.display_family, 36, "bold"))

        body = ttk.Frame(root, padding=(32, 21, 32, 19))
        body.pack(fill="x")
        version_header = ttk.Frame(body)
        version_header.pack(fill="x")
        ttk.Label(version_header, text="Game version", style="Heading.TLabel").pack(side="left")
        ttk.Label(version_header, text="32-bit builds are experimental", style="Muted.TLabel").pack(side="right")
        self.choices(body, launch.VERSIONS, self.version)
        asset_header = ttk.Frame(body)
        asset_header.pack(fill="x", pady=(15, 0))
        ttk.Label(asset_header, text="Asset pack", style="Heading.TLabel").pack(side="left")
        self.original_text_choice = ttk.Checkbutton(asset_header, text="Original text", variable=self.original_text)
        self.original_text_choice.pack(side="right")
        self.asset_choices = self.choices(body, launch.ASSETS, self.assets)
        ttk.Label(body, textvariable=self.asset_hint, style="Muted.TLabel").pack(anchor="w", pady=(6, 0))

        ttk.Label(body, text="Installation folder", style="Heading.TLabel").pack(anchor="w", pady=(14, 0))
        location = ttk.Frame(body)
        location.pack(fill="x", pady=(6, 0))
        ttk.Entry(location, textvariable=self.directory, state="readonly").pack(side="left", fill="x", expand=True)
        ttk.Button(location, text="Browse…", command=self.browse).pack(side="left", padx=(7, 0))
        self.reset = ttk.Button(location, text="Reset", command=self.reset_directory)
        self.reset.pack(side="left", padx=(7, 0))

        ttk.Separator(body).pack(fill="x", pady=(18, 14))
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

        ttk.Separator(root).pack(fill="x")
        footer = ttk.Frame(root, padding=(32, 13, 32, 14), style="Footer.TFrame")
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
        self.family = next(family for family in ("Inter", "Segoe UI", "DejaVu Sans", "TkDefaultFont")
                           if family in installed or family == "TkDefaultFont")
        self.display_family = next((family for family in ("Georgia", "DejaVu Serif") if family in installed),
                                   self.family)
        style = ttk.Style(self.root)
        style.theme_use("clam")
        style.configure(".", background=BACKGROUND, foreground=TEXT, font=(self.family, 10),
                        bordercolor=BORDER, lightcolor=BORDER, darkcolor=BORDER, focuscolor=ACCENT)
        style.map(".", foreground=[("disabled", "#829aa0")])
        style.configure("Heading.TLabel", font=(self.family, 10, "bold"))
        style.configure("Muted.TLabel", foreground=MUTED, font=(self.family, 9))
        style.configure("TSeparator", background=BORDER)
        for name in ("TEntry", "TCombobox"):
            style.configure(name, padding=7, fieldbackground=SURFACE, insertcolor=TEXT, arrowcolor=ACCENT)
            style.map(name, fieldbackground=[("readonly", SURFACE), ("disabled", BACKGROUND)],
                      bordercolor=[("focus", ACCENT)], selectbackground=[("!disabled", "#276050")],
                      selectforeground=[("!disabled", TEXT)])
        self.root.option_add("*TCombobox*Listbox.background", SURFACE)
        self.root.option_add("*TCombobox*Listbox.foreground", TEXT)
        self.root.option_add("*TCombobox*Listbox.selectBackground", "#276050")
        self.root.option_add("*TCombobox*Listbox.font", (self.family, 10))
        style.configure("TButton", background=SURFACE, padding=(12, 7), relief="flat")
        style.map("TButton", background=[("disabled", BACKGROUND), ("active", "#274653")],
                  bordercolor=[("focus", ACCENT)])
        style.layout("Choice.TRadiobutton", style.layout("Toolbutton"))
        style.configure("Choice.TRadiobutton", background=SURFACE, padding=(9, 8), relief="flat",
                        font=(self.family, 10, "bold"))
        style.map("Choice.TRadiobutton", foreground=[("disabled", "#829aa0"), ("selected", ACCENT)],
                  background=[("disabled", BACKGROUND), ("selected", "#1e443e"), ("active", "#274653")],
                  bordercolor=[("focus", ACCENT), ("selected", "#5d9d8a")])
        style.configure("TCheckbutton", indicatorbackground=SURFACE, indicatorforeground="#102a24",
                        indicatormargin=(0, 0, 7, 0))
        style.map("TCheckbutton", background=[("disabled", BACKGROUND), ("active", BACKGROUND)],
                  indicatorbackground=[("selected", "!disabled", ACCENT)])
        style.configure("Footer.TFrame", background="#0c1c23")
        style.configure("Status.TLabel", background="#0c1c23", foreground=MUTED)
        style.configure("Ready.TLabel", background="#0c1c23", foreground=ACCENT)
        style.configure("Play.TButton", background=ACCENT, foreground="#102a24", padding=(20, 10),
                        font=(self.family, 10, "bold"))
        style.map("Play.TButton", background=[("disabled", SURFACE), ("active", "#b1f1d6")],
                  bordercolor=[("focus", "#edf9e8")])

    def choices(self, parent: ttk.Frame, labels: dict[str, str], variable: tk.StringVar) -> dict[str, ttk.Radiobutton]:
        row = ttk.Frame(parent)
        row.pack(fill="x", pady=(6, 0))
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
        return launch.variant_for(self.version.get(), self.language.get(), mode=self.mode)

    @property
    def mode(self) -> str:
        return self.play_mode.get() if self.version.get() == "hd32" else launch.SOLO

    @property
    def profile(self) -> str:
        return launch.installation_name(self.variant, self.assets.get(), self.original_text.get())

    def installation(self, profile: str | None = None) -> Path:
        profile = self.profile if profile is None else profile
        return self.overrides.get(profile, launch.PLAY_ROOT / profile)

    def installed_classic_language(self) -> str:
        for language, variant in launch.CLASSIC16_VARIANTS.items():
            profile = launch.installation_name(variant, self.assets.get(), self.original_text.get())
            try:
                if launch.find_executable(self.installation(profile), launch.BUILDS[variant]):
                    return language
            except OSError:
                continue
        return next(iter(launch.CLASSIC16_VARIANTS))

    def refresh(self, *_args: str) -> None:
        version = self.version.get()
        classic16 = version == "classic16"
        if self.assets.get() == "rgb" and (classic16 or not launch.BUILDS[version].hd):
            self.assets.set("free")
            return
        language = self.language_preference
        if classic16 and language not in launch.CLASSIC16_VARIANTS:
            language = self.installed_classic_language()
        mode = self.mode
        joining = mode == launch.JOIN_LAN
        self.language.set(language)
        self.language_choice.configure(values=tuple(launch.CLASSIC16_VARIANTS if classic16 else launch.LANGUAGES))
        build = launch.BUILDS[self.variant]
        self.asset_choices["rgb"].configure(state="normal" if build.hd else "disabled")
        self.original_text_choice.configure(state="disabled" if self.assets.get() == "original" else "normal")
        self.size_choice.configure(state="normal" if build.hd else "disabled")
        self.scale_choice.configure(state="readonly" if build.hd else "disabled")
        self.map_scale_choice.configure(state="readonly" if build.hd else "disabled")
        self.fixes_choice.configure(state="normal" if build.hd else "disabled")
        self.intro_choice.configure(state="disabled" if build.fixed_language else "normal")
        self.wine8_choice.configure(state="normal" if build.win16 else "disabled")
        if version == "hd32":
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
            "original": "Use a prepared installation with both language packs."
            if not build.fixed_language else "Use a prepared installation of the matching retail edition.",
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
    root = tk.Tk()
    Launcher(root)
    root.mainloop()
