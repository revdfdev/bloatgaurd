# Shizuku UserService (instantiated by Shizuku server via reflection) & AIDL stubs
-keep class io.github.revdfdev.bloatguard.shell.ShellService {
    public <init>(...);
}
-keep class io.github.revdfdev.bloatguard.shell.IShellService** { *; }
-keep class io.github.revdfdev.bloatguard.shell.IRemoteProcess** { *; }
-keep class rikka.shizuku.** { *; }
-dontwarn rikka.shizuku.**
