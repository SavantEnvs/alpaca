// alpaca::deserialize over the remaining type parsers: array, deque, list, pair, tuple,
// unique_ptr, bitset, duration, optional, variant, nested structs.
#include <alpaca/alpaca.h>
#include <array>
#include <bitset>
#include <chrono>
#include <cstdint>
#include <deque>
#include <list>
#include <memory>
#include <optional>
#include <string>
#include <system_error>
#include <tuple>
#include <utility>
#include <variant>
#include <vector>

struct Leaf {
  int16_t x;
  std::string label;
};

struct Misc {
  std::array<uint16_t, 3> arr;
  std::deque<int32_t> dq;
  std::list<std::string> ls;
  std::pair<uint8_t, std::string> pr;
  std::tuple<int8_t, double> tp;
  std::unique_ptr<Leaf> up;
  std::bitset<24> bits;
  std::chrono::duration<int64_t, std::milli> dur;
  std::variant<int32_t, std::string, std::vector<char>> var;
  Leaf leaf;
};

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
  std::vector<uint8_t> bytes(data, data + size);
  std::error_code ec;
  (void)alpaca::deserialize<Misc>(bytes, ec);
  return 0;
}
