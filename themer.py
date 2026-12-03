#!/usr/bin/env python3

import argparse
import configparser
import os
import signal
import subprocess
import sys

from argparse import ArgumentParser, Namespace
from string import Template


def parse_arguments() -> Namespace:
    parser: ArgumentParser = argparse.ArgumentParser()

    _ = parser.add_argument("--config", action="store", required=True, type=str)
    _ = parser.add_argument("--theme", action="store", required=False, type=str)
    _ = parser.add_argument("--list", action="store_true", required=False)
    _ = parser.add_argument("--print", action="store_true", required=False)

    args: Namespace = parser.parse_args()
    if not args.list and not args.theme:
        parser.print_usage()
        sys.exit(1)

    return args


class ThemeAdapter:

    _DEFAULT_THEME_FIELDS: list[str] = [
        "primary",
        "secondary",
        "tertiary",
        "foreground",
        "error",
        "wallpaper",
        "font",
    ]
    _DEFAULT_THEME_PREFIX: str = "theme-"

    _TEMPLATE_FIELD: str = "template"
    _OUTPUT_FIELD: str = "output"

    _REQUIRED_FIELDS: set[str] = {_TEMPLATE_FIELD, _OUTPUT_FIELD}

    def __init__(self, filename: str, theme: str | None = None) -> None:
        self._config = configparser.RawConfigParser()
        try:
            if not self._config.read(filename):
                raise FileNotFoundError(f"Configuration file not found: '{filename}'")
        except OSError as e:
            raise e
        if theme is None:
            return
        self._theme = theme
        try:
            default_keys: list[str] = [key for key in self._get_theme_section()]
            if default_keys != self._DEFAULT_THEME_FIELDS:
                raise ValueError(
                    f"Expected theme field(s) in 'theme-{theme}' section: {", ".join(self._DEFAULT_THEME_FIELDS)}"
                )
        except configparser.NoSectionError:
            raise ValueError(
                f"No theme section found: '{self._DEFAULT_THEME_PREFIX}{self._theme}'"
            )

    @property
    def sections(self) -> list[tuple[str, str, str]]:
        return self._render_sections()

    @property
    def themes(self) -> list[str]:
        return [
            section.removeprefix(self._DEFAULT_THEME_PREFIX)
            for section in self._config.sections()
            if section.startswith(self._DEFAULT_THEME_PREFIX)
        ]

    def _render_sections(self) -> list[tuple[str, str, str]]:
        sections: list[tuple[str, str, str]] = []
        for section in self._config.sections():
            if section.startswith(self._DEFAULT_THEME_PREFIX):
                continue

            try:
                output: str = self._render_section(section)
            except Exception as e:
                raise e

            sections.append(
                (section, self._get_section(section)[self._OUTPUT_FIELD], output)
            )

        return sections

    def _render_section(self, section: str) -> str:
        missing_fields: set[str] = (
            self._REQUIRED_FIELDS - self._get_section(section).keys()
        )
        if missing_fields:
            raise ValueError(
                f"Missing field(s) in section '{section}': {', '.join(missing_fields)}"
            )

        template: Template = Template(self._get_section(section)[self._TEMPLATE_FIELD])
        output: str = template.safe_substitute(
            {key: value for key, value in self._get_theme_section().items()}
        )
        output = Template(output).safe_substitute({'hash': '#'})


        return output

    def _get_section(self, section: str) -> dict[str, str]:
        return dict(self._config.items(section))

    def _get_theme_section(self) -> dict[str, str]:
        return self._get_section(section=f"{self._DEFAULT_THEME_PREFIX}{self._theme}")


def main(args: Namespace) -> None:
    try:
        sections: list[tuple[str, str, str]] = ThemeAdapter(
            args.config, args.theme
        )
    except Exception as e:
        print(e)
        sys.exit(1)

    if args.list:
        for theme in sections.themes:
            print(theme)
        return

    for section, filename, output in sections.sections:
        if args.print:
            print(f"\n[{section}] {filename}\n{output}")
        else:
            with open(filename, "w") as file:
                file.write(output)

    hyprland: subprocess.CompletedProcess[str] = subprocess.run(
        ["pgrep", "-x", "Hyprland"], capture_output=True, text=True
    )

    if hyprland.stdout:
        subprocess.run(["killall", "-q", "hyprpaper"])
        subprocess.Popen(
            ["hyprpaper"],
            start_new_session=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )

        ghostty: subprocess.CompletedProcess[str] = subprocess.run(
            ["pgrep", "-x", "ghostty"], capture_output=True, text=True
        )
        for pid in ghostty.stdout.split():
            os.kill(int(pid), signal.SIGUSR2)

        subprocess.run(["makoctl", "reload"])
        subprocess.run(["hyprctl", "reload", "-q"])

if __name__ == "__main__":
    main(parse_arguments())
