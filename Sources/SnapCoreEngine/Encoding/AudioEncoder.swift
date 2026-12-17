//
//  AudioEncoder.swift
//  SnapCore
//
//  Created by Aryan Rogye on 12/17/26.
//

import AVFoundation

public final class AudioEncoder {

    private var converter: AVAudioConverter?

    /// Output Format
    let outputFormat = AVAudioFormat(settings: [
        AVFormatIDKey: kAudioFormatMPEG4AAC,
        AVSampleRateKey: 48000,
        AVNumberOfChannelsKey: 2
    ])

    var onEncodedAudio: ((Data, CMTime) -> Void)?

    public init() {

    }

    private func prepareConverter(inputFormat: AVAudioFormat, outputFormat: AVAudioFormat) {
        converter = AVAudioConverter(
            from: inputFormat,
            to: outputFormat
        )
        converter?.bitRate = 128_000
    }

    public func encode(_ sampleBuffer: CMSampleBuffer, usingFormat inputFormat: AVAudioFormat) -> (Data, Data)? {
        guard let outputFormat else {
            print("Cant Encode, Output Format Cant Be Nil")
            return nil
        }

        if converter == nil {
            prepareConverter(inputFormat: inputFormat, outputFormat: outputFormat)
        }
        guard let converter else {
            print("Cant Create Converter")
            return nil
        }

        guard let pcmBuffer = makePCMBuffer(
            from: sampleBuffer,
            usingFormat: inputFormat
        ) else {
            print("Cant Create PCM Buffer")
            return nil
        }

        let compressedBuffer = AVAudioCompressedBuffer(
            format: outputFormat,
            packetCapacity: 1,
            maximumPacketSize: converter.maximumOutputPacketSize
        )

        var error: NSError?
        var suppliedInput = false

        let result = converter.convert(
            to: compressedBuffer,
            error: &error,
            withInputFrom: { packetCount, status in
                guard !suppliedInput else {
                    status.pointee = .noDataNow
                    return nil
                }

                suppliedInput = true
                status.pointee = .haveData

                return pcmBuffer
            }
        )

        guard result != .error else {
            print("Audio encoding failed:", error?.localizedDescription ?? "Unknown error")
            return nil
        }

        guard compressedBuffer.byteLength > 0 else { return nil }

        let data = Data(
            bytes: compressedBuffer.data,
            count: Int(compressedBuffer.byteLength)
        )

        guard let cookie = converter.magicCookie else { return nil }

        return (data, cookie)
    }

    private func makePCMBuffer(
        from sampleBuffer: CMSampleBuffer,
        usingFormat inputFormat: AVAudioFormat
    ) -> AVAudioPCMBuffer? {

        let frameCount = AVAudioFrameCount(
            CMSampleBufferGetNumSamples(sampleBuffer)
        )

        guard let buffer = AVAudioPCMBuffer(
            pcmFormat: inputFormat,
            frameCapacity: frameCount
        ) else { return nil }

        buffer.frameLength = frameCount

        let status = CMSampleBufferCopyPCMDataIntoAudioBufferList(
            sampleBuffer,
            at: 0,
            frameCount: Int32(frameCount),
            into: buffer.mutableAudioBufferList
        )

        guard status == noErr else { return nil }

        return buffer
    }

    public static func getFormat(from buffer: CMSampleBuffer) -> AVAudioFormat? {
        guard let description = CMSampleBufferGetFormatDescription(buffer) else {
            return nil
        }

        return AVAudioFormat(cmAudioFormatDescription: description)
    }
}
