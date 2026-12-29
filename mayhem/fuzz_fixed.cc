// alpaca::deserialize with fixed_length_encoding (fixed-width container sizes).
#include <alpaca/alpaca.h>
#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <system_error>
#include <vector>

struct Inner {
  uint8_t a;
  std::string name;
};

struct Shape {
  std::vector<std::string> names;
  std::map<std::string, int32_t> counts;
  std::set<int32_t> ids;
  std::vector<Inner> inner;
  std::vector<uint8_t> blob;
};

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
  std::vector<uint8_t> bytes(data, data + size);
  std::error_code ec;
  (void)alpaca::deserialize<alpaca::options::fixed_length_encoding, Shape>(bytes, ec);
  return 0;
}
