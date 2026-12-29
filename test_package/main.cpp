// MSVC keeps __cplusplus at 199711L unless /Zc:__cplusplus is given
#ifdef _MSVC_LANG
static_assert(_MSVC_LANG >= 201703L, "forking_machine must require C++17");
#else
static_assert(__cplusplus >= 201703L, "forking_machine must require C++17");
#endif

#include <forking_machine/machine.h>   // your real headers

int main() {}
