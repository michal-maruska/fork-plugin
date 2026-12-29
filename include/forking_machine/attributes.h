#pragma once

#if defined(__GNUC__) || defined(__clang__)
#  define FORKING_PRINTF(fmt_idx, args_idx) __attribute__((format(printf, fmt_idx, args_idx)))
#else
#  define FORKING_PRINTF(fmt_idx, args_idx)
#endif
