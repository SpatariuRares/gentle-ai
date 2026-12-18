package main

import (
	"errors"
	"fmt"
	"os"
	"os/exec"
	"slices"
	"syscall"

	"github.com/gentleman-programming/gentle-ai/v5/internal/app"
	"github.com/gentleman-programming/gentle-ai/v5/internal/shellinstaller"
	"github.com/gentleman-programming/gentle-ai/v5/internal/update"
)

// version is set by GoReleaser via ldflags at build time.
var version = "dev"

func main() {
	// Fork builds are replaced only by the explicit, fast-forward installer.
	if err := os.Setenv("GENTLE_AI_NO_SELF_UPDATE", "1"); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	update.Tools = slices.DeleteFunc(update.Tools, func(t update.ToolInfo) bool { return t.Name == "gentle-ai" })
	app.Version = app.ResolveVersion(version)

	if err := app.Run(); err != nil {
		fmt.Fprintf(os.Stderr, "Error: %v\n", err)
		os.Exit(exitCode(os.Args[1:], err))
	}
}

func exitCode(args []string, err error) int {
	if len(args) == 0 || args[0] != "shell" {
		return 1
	}
	var failure *shellinstaller.PrivateRuntimeError
	if errors.As(err, &failure) {
		return 1 // Installation/readback failures outrank any nested child status.
	}
	var child *exec.ExitError
	if errors.As(err, &child) && child.ProcessState != nil {
		if code := child.ExitCode(); code > 0 {
			return code
		}
		if status, ok := child.Sys().(syscall.WaitStatus); ok && status.Signaled() {
			return 128 + int(status.Signal())
		}
	}
	return 1
}
