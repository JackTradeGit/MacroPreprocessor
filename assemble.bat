processing-java.exe --sketch=%~dp0 --run --input %*
.\input\customasm_v0.14.2.exe %1.obj -f binary -o %1.obin -- -f annotated -o %1.olst -- -f relative-symbols -o %1.osym