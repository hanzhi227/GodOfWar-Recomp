# Written by `recomp modules`: the game's DLLs that are translated with it (framework/win64/win64.mk,
# MODULES). Change the list with that command; it writes this file again.
MODULES = libscepad libscejobmanager bink2w64 libscegnm libscegpuaddress
libscepad_FILE = libScePad.dll
libscepad_OPTS = --rebase 160000000
libscejobmanager_FILE = libSceJobManager.dll
libscejobmanager_OPTS = --rebase 160100000
bink2w64_FILE = bink2w64.dll
bink2w64_OPTS = --rebase 160200000
libscegnm_FILE = libSceGnm.dll
libscegnm_OPTS = --rebase 160300000
libscegpuaddress_FILE = libSceGpuAddress.dll
libscegpuaddress_OPTS = --rebase 160400000
