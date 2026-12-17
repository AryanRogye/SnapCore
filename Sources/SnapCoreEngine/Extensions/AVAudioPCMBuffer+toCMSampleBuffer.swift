//
//  AVAudioPCMBuffer+toCMSampleBuffer.swift
//  SnapCore
//
//  Created by Aryan Rogye on 12/17/26.
//

import AVFoundation
import CoreMedia

extension AVAudioPCMBuffer {

    public func toCMSampleBuffer(at time: CMTime) -> CMSampleBuffer? {

        guard frameLength > 0 else {
            print("Frame Length is <= 0")
            return nil
        }

        var sampleBuffer: CMSampleBuffer?

        var timing = CMSampleTimingInfo(
            duration: CMTime(
                value: 1,
                timescale: CMTimeScale(format.sampleRate)
            ),
            presentationTimeStamp: time,
            decodeTimeStamp: .invalid
        )

        var status = CMSampleBufferCreate(
            allocator: kCFAllocatorDefault,
            dataBuffer: nil,
            dataReady: false,
            makeDataReadyCallback: nil,
            refcon: nil,
            formatDescription: format.formatDescription,
            sampleCount: Int(frameLength),
            sampleTimingEntryCount: 1,
            sampleTimingArray: &timing,
            sampleSizeEntryCount: 0,
            sampleSizeArray: nil,
            sampleBufferOut: &sampleBuffer
        )

        guard status == noErr, let sampleBuffer else {
            print("Cannot Create Sample Buffer: \(status)")
            return nil
        }

        let bufferStatus = CMSampleBufferSetDataBufferFromAudioBufferList(
            sampleBuffer,
            blockBufferAllocator: kCFAllocatorDefault,
            blockBufferMemoryAllocator: kCFAllocatorDefault,
            flags: 0,
            bufferList: audioBufferList
        )

        guard bufferStatus == noErr else {
            print("Buffer Status: \(bufferStatus)")
            return nil
        }

        status = CMSampleBufferSetDataReady(sampleBuffer)
        guard status == noErr else {
            print("Buffer Ready Status: \(status)")
            return nil
        }

        return sampleBuffer
    }
}
