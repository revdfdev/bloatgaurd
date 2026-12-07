package io.github.revdfdev.bloatguard.shell;

import io.github.revdfdev.bloatguard.shell.IRemoteProcess;

/** The Shizuku user service: starts commands with Shizuku's identity (shell, or root). */
interface IShellService {
    void destroy() = 16777114;
    IRemoteProcess start(in String[] command) = 1;
}
