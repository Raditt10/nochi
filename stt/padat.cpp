// Packs a Whisper model from 5 into 4 bits per weight (Q4_K), a sixth smaller. It hears the same.
// Usage: padat IN OUT. install.sh builds it with the ggml of whisper.cpp.
#include "ggml.h"
#include <algorithm>
#include <cstdio>
#include <stdexcept>
#include <string>
#include <thread>
#include <vector>

int main(int argc, char** argv) try {
    FILE* in = argc == 3 ? fopen(argv[1], "rb") : nullptr;
    FILE* out = in ? fopen(argv[2], "wb") : nullptr;
    if (!out)
        throw std::runtime_error("Usage: padat IN OUT");
    const auto read = [&](void* data, size_t size) { if (fread(data, 1, size, in) != size) throw std::runtime_error("the model is cut off"); };
    const auto write = [&](const void* data, size_t size) { if (fwrite(data, 1, size, out) != size) throw std::runtime_error("cannot write, is the disk full?"); };
    const auto copy = [&](size_t size) { std::vector<char> data(size); read(data.data(), size); write(data.data(), size); };
    const auto number = [&] { int value; read(&value, 4); write(&value, 4); return value; };

    const auto type = GGML_TYPE_Q4_K;
    ggml_free(ggml_init({1024, nullptr, true})); // fills the tables for 16-bit numbers
    ggml_quantize_init(type);
    int header[12];
    read(header, sizeof header);
    header[11] = header[11] / 1000 * 1000 + GGML_FTYPE_MOSTLY_Q4_K;
    write(header, sizeof header);
    const size_t mels = number(), bins = number();
    copy(mels * bins * 4);
    for (int words = number(); words > 0; words--)
        copy(number());

    int head[3]; // dimensions, length of the name, type
    while (fread(head, 4, 3, in) == 3) {
        std::vector<int> size(head[0]);
        read(size.data(), size.size() * 4);
        std::string name(head[1], 0);
        read(&name[0], name.size());
        int64_t count = 1;
        for (const int length : size)
            count *= length;
        const auto from = static_cast<ggml_type>(head[2]);
        std::vector<char> data(ggml_row_size(from, count));
        read(data.data(), data.size());
        if (ggml_is_quantized(from)) {
            const int64_t width = size[0], rows = count / width, jobs = std::max(1u, std::thread::hardware_concurrency());
            std::vector<char> packed(ggml_row_size(type, count));
            std::vector<std::thread> threads;
            for (int64_t job = 0; job < jobs; job++)
                threads.emplace_back([&, job] {
                    const int64_t first = rows * job / jobs, amount = rows * (job + 1) / jobs - first;
                    if (!amount)
                        return;
                    std::vector<float> weights(amount * width);
                    ggml_get_type_traits(from)->to_float(data.data() + first * ggml_row_size(from, width), weights.data(), weights.size());
                    ggml_quantize_chunk(type, weights.data(), packed.data() + first * ggml_row_size(type, width), 0, amount, width, nullptr);
                });
            for (auto& thread : threads)
                thread.join();
            head[2] = type;
            data.swap(packed);
        }
        write(head, sizeof head);
        write(size.data(), size.size() * 4);
        write(name.data(), name.size());
        write(data.data(), data.size());
    }
    if (fclose(out))
        throw std::runtime_error("cannot write, is the disk full?");
} catch (const std::exception& error) {
    fprintf(stderr, "%s\n", error.what());
    return 1;
}
