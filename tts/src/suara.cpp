// Speaks the text on stdin with Supertonic 3. The next sentences are made while the first one plays.
// Usage: suara FOLDER VOICE SPEED PLAYER, where PLAYER is a command that takes raw 16-bit stereo sound of 44100 Hz.
// Build: g++ -std=c++17 -O2 suara.cpp helper.cpp -lonnxruntime -Wl,-rpath,'$ORIGIN' -o ../suara
//        (helper.* is the C++ example of Supertonic, unchanged; needs the headers of ONNX Runtime and nlohmann-json)
#include "helper.h"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fcntl.h>

int main(int argc, char* argv[]) try {
    if (argc != 5) {
        std::cerr << "Usage: suara FOLDER VOICE SPEED PLAYER < text\n";
        return 2;
    }
    const std::string folder = argv[1], models = folder + "/onnx";
    Ort::Env env(ORT_LOGGING_LEVEL_ERROR);
    Ort::SessionOptions options;
    options.SetIntraOpNumThreads(4); // more is not faster, and waiting threads would keep the whole processor busy
    options.AddConfigEntry("session.intra_op.allow_spinning", "0");
    options.DisableCpuMemArena(); // both only hold on to memory, without them it needs a fifth less and is as fast
    options.DisableMemPattern();
    const auto parts = loadOnnxAll(env, models, options);
    const auto letters = loadTextProcessor(models);
    TextToSpeech voice(loadCfgs(models), letters.get(), parts.dp.get(), parts.text_enc.get(), parts.vector_est.get(), parts.vocoder.get());
    const auto style = loadVoiceStyle({folder + "/voice_styles/" + argv[2] + ".json"});
    auto memory = Ort::MemoryInfo::CreateCpu(OrtArenaAllocator, OrtMemTypeDefault);
    const int rate = voice.getSampleRate();

    FILE* player = nullptr;
    std::string piece;
    for (std::string word; std::cin >> word;) {
        piece += (piece.empty() ? "" : " ") + word;
        const bool ends = strchr(".!?", word.back()), pauses = strchr(",;:", word.back());
        if (!ends && !(pauses && piece.size() > 40) && piece.size() < 200 && (std::cin >> std::ws).good())
            continue; // a long sentence is cut at a comma, so that the sound starts soon and goes on without a gap
        const auto wav = voice.batch(memory, {piece}, {"id"}, style, 8, std::stof(argv[3])).wav;
        clearTensorBuffers();
        piece.clear();

        // It comes with half a second of silence on both sides, a breath is enough
        const auto loud = [](float sample) { return std::abs(sample) > 0.006f; };
        const auto first = std::find_if(wav.begin(), wav.end(), loud);
        const auto last = std::find_if(wav.rbegin(), wav.rend(), loud).base();
        if (first >= last)
            continue;
        const auto from = first - std::min<long>(first - wav.begin(), rate / 25), to = last + std::min<long>(wav.end() - last, rate / 4);
        std::vector<int16_t> sound;
        for (auto sample = from; sample != to; ++sample)
            sound.insert(sound.end(), 2, static_cast<int16_t>(std::tanh(*sample * 2.2f) * 32767)); // louder, it speaks softly

        if (!player) {
            player = popen(argv[4], "w");
            if (!player)
                return 1;
            fcntl(fileno(player), F_SETPIPE_SZ, 1 << 20); // room for 6 seconds, so there is no gap while the next one is made
        }
        if (fwrite(sound.data(), sizeof(int16_t), sound.size(), player) < sound.size() || fflush(player))
            break;
    }
    return player && pclose(player) ? 1 : 0;
} catch (const std::exception& error) { // such as a missing model
    std::cerr << error.what() << "\n";
    return 1;
}
