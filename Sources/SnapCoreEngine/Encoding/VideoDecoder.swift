//
//  VideoDecoder.swift
//  SnapCore
//
//  Created by Aryan Rogye on 12/16/26.
//

import AVFoundation
import CoreMedia

public final class VideoDecoder {

    public static func getFormatDescription(
        sps: Data.SubSequence,
        pps: Data.SubSequence
    ) -> CMFormatDescription? {
        var formatDescription: CMFormatDescription?

        let status = sps.withUnsafeBytes { spsBytes in
            pps.withUnsafeBytes { ppsBytes in

                let pointers: [UnsafePointer<UInt8>] = [
                    spsBytes.bindMemory(to: UInt8.self).baseAddress!,
                    ppsBytes.bindMemory(to: UInt8.self).baseAddress!
                ]

                let sizes = [sps.count, pps.count]

                return CMVideoFormatDescriptionCreateFromH264ParameterSets(
                    allocator: kCFAllocatorDefault,
                    parameterSetCount: 2,
                    parameterSetPointers: pointers,
                    parameterSetSizes: sizes,
                    nalUnitHeaderLength: 4,
                    formatDescriptionOut: &formatDescription
                )
            }
        }

        guard status == noErr, let formatDescription else {
            print("Failed to create format description: \(status)")
            return nil
        }

        return formatDescription
    }

    public static func createLiveH264SampleBuffer(
        h264Data: Data,
        formatDescription: CMFormatDescription,
        displayImmediately: Bool,
        withTime time: CMTime? = nil,
    ) throws -> CMSampleBuffer {

        /// create and populate the BlockBuffer with the h264 data
        let blockBuffer = try CMBlockBuffer.allocateAndCopy(data: h264Data)

        var timing: CMSampleTimingInfo? = nil

        if let time {
            timing = CMSampleTimingInfo(
                duration: .invalid,
                presentationTimeStamp: time,
                decodeTimeStamp: .invalid
            )
        }

        /// create a sample buffer using the information
        let sampleBuffer = try CMSampleBuffer.createSampleBuffer(
            h264Data: h264Data,
            blockBuffer: blockBuffer,
            formatDescription: formatDescription,
            withTimingInfo: timing
        )

        /// Attach DisplayImmediately flag
        if displayImmediately {
            CMSampleBuffer.attachDisplayImmediatelyFlag(sampleBuffer: sampleBuffer)
        }

        return sampleBuffer
    }
}
