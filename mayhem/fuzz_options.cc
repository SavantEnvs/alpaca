// alpaca::deserialize with header/CRC/version/endianness/strict option sets.
#include <alpaca/alpaca.h>
#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <system_error>
#include <vector>

struct Shape {
  uint32_t id;
  std::vector<std::string> names;
  std::map<std::string, int32_t> counts;
  std::set<int32_t> ids;
};

using alpaca::options;

template <options O> static void run(std::vector<uint8_t> &bytes) {
  std::error_code ec;
  (void)alpaca::deserialize<O, Shape>(bytes, ec);
}

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
  if (size < 1)
    return -1;
  // First byte selects the option set; the rest is the serialized buffer.
  std::vector<uint8_t> bytes(data + 1, data + size);
  switch (data[0] & 7) {
  case 0: run<options::with_version | options::with_checksum>(bytes); break;
  case 1: run<options::with_checksum | options::big_endian>(bytes); break;
  case 2: run<options::with_version | options::big_endian | options::strict>(bytes); break;
  case 3: run<options::with_version | options::with_checksum | options::big_endian | options::strict>(bytes); break;
  case 4: run<options::big_endian | options::fixed_length_encoding>(bytes); break;
  case 5: run<options::with_checksum | options::fixed_length_encoding | options::strict>(bytes); break;
  case 6: run<options::big_endian>(bytes); break;
  default: run<options::strict>(bytes); break;
  }
  return 0;
}
