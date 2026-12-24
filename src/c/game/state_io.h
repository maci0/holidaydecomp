/* state_io.h: routines of STATEIO.PAS the C calls. */
#ifndef STATE_IO_H
#define STATE_IO_H

#include "types.h"

extern void GameResourceShutdownHook(void);
extern void InitializeGameOptions(void);
extern void LoadAndValidateInstallationPaths(void);

extern void WriteTerrainSnapshot(void *StateFile);
extern void ReadCoreGameState(void *StateFile);
extern void WriteCoreGameState(void *StateFile);

#endif
