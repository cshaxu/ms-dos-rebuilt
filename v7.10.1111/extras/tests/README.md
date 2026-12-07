# Registry probe execution

The retained BAT files assemble and run the registry probes in a populated historical build stage. Their extractors and fixtures document the tested routines. Use the runner and tools prepared by the version build.

After generating the fixture ASM in the stage bios directory, copy the chosen BAT file to the stage root as build.bat. From the stage root, invoke its existing private-desktop runner with the same DOSBox configuration used by the production build.

```bat
copy /b /y probe.bat build.bat
if exist BUILD.OK del BUILD.OK
runner.exe "%DOSBOX%" "%CD%" "\"%DOSBOX%\" -noconsole -conf \"%CD%\build.conf\""
if errorlevel 1 exit /b 1
findstr /x /c:"PASS " /c:"PASS" BUILD.OK
```

Set DOSBOX from extras/tools/dosbuild/host-tools.cmd before invoking the runner. Check the runner exit code before reading BUILD.OK. Replace probe.bat with the BAT file for the selected fixture.

T30 removed four duplicate host CMD wrappers. The DOS BAT probes and extractors remain available. Test behavior and negative controls are described with their fixtures.
