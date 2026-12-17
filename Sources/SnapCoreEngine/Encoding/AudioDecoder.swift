//
//  AudioDecoder.swift
//  SnapCore
//
//  Created by Aryan Rogye on 12/17/26.
//

import AVFoundation

public final class AudioDecoder {
    let aacFormat = AVAudioFormat(settings: [
        AVFormatIDKey: kAudioFormatMPEG4AAC,
        AVSampleRateKey: 48_000,
        AVNumberOfChannelsKey: 2
    ])
    let pcmFormat = AVAudioFormat(
        commonFormat: .pcmFormatFloat32,
        sampleRate: 48_000,
        channels: 2,
        interleaved: true
    )

    public init() {}

    private var converter: AVAudioConverter?

    private func prepareConverter(inputFormat: AVAudioFormat, outputFormat: AVAudioFormat) {

        converter = AVAudioConverter(
            from: inputFormat,
            to: outputFormat
        )
    }

    public func decodeAndGetCMSampleBufferAtTime(
        withCookie
        cookie: Data,
        audio: Data,
        time: CMTime
    ) -> (CMSampleBuffer?, CMTime)? {
        guard let pcmBuffer = decodeAndGetPCMBuffer(withCookie: cookie, audio: audio) else {
            return nil
        }

        let returnTime = time + CMTime(
            value: CMTimeValue(pcmBuffer.frameLength),
            timescale: CMTimeScale(pcmBuffer.format.sampleRate)
        )

        return (pcmBuffer.toCMSampleBuffer(at: time), returnTime)
    }

    public func decodeAndGetPCMBuffer(withCookie cookie: Data, audio: Data) -> AVAudioPCMBuffer? {
        guard let aacFormat else {
            print("AAC Format Is Nil")
            return nil
        }
        guard let pcmFormat else {
            print("PCM Format Is Nil")
            return nil
        }

        if converter == nil {
            prepareConverter(inputFormat: aacFormat, outputFormat: pcmFormat)
            converter?.magicCookie = cookie
        }

        guard let converter else {
            print("Cant Create Converter")
            return nil
        }

        let compressedBuffer = AVAudioCompressedBuffer(
            format: aacFormat,
            packetCapacity: 1,
            maximumPacketSize: audio.count
        )

        audio.withUnsafeBytes { bytes in
            guard let address = bytes.baseAddress else { return }

            compressedBuffer.data.copyMemory(
                from: address,
                byteCount: audio.count
            )
        }

        compressedBuffer.byteLength = UInt32(audio.count)
        compressedBuffer.packetCount = 1

        compressedBuffer.packetDescriptions?[0] = AudioStreamPacketDescription(
            mStartOffset: 0,
            mVariableFramesInPacket: 0,
            mDataByteSize: UInt32(audio.count)
        )


        guard let pcmBuffer = AVAudioPCMBuffer(
            pcmFormat: pcmFormat,
            frameCapacity: 1024
        ) else { return nil }

        var error: NSError?
        var suppliedInput = false

        let result = converter.convert(
            to: pcmBuffer,
            error: &error,
            withInputFrom: { _, status in
                guard !suppliedInput else {
                    status.pointee = .noDataNow
                    return nil
                }

                suppliedInput = true
                status.pointee = .haveData

                return compressedBuffer
            }
        )

        guard result != .error else {
            print("Audio decoding failed:", error as Any)
            return nil
        }

        guard pcmBuffer.frameLength > 0 else {
            return nil
        }

        return pcmBuffer
    }
}
