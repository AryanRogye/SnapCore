//
//  CMSampleBuffer+createSampleBuffer.swift
//  SnapCore
//
//  Created by Aryan Rogye on 12/16/26.
//

import CoreMedia

extension CMSampleBuffer {
    public static func createSampleBuffer(
        h264Data: Data,
        blockBuffer: CMBlockBuffer,
        formatDescription: CMFormatDescription
    ) throws -> CMSampleBuffer {
        var sampleSize = h264Data.count
        var sampleBuffer: CMSampleBuffer?

        var status = CMSampleBufferCreateReady(
            allocator: kCFAllocatorDefault,
            dataBuffer: blockBuffer,
            formatDescription: formatDescription,
            sampleCount: 1,
            sampleTimingEntryCount: 0, // No timing array needed when displaying immediately
            sampleTimingArray: nil,
            sampleSizeEntryCount: 1,
            sampleSizeArray: &sampleSize,
            sampleBufferOut: &sampleBuffer
        )
        guard status == noErr, let sampleBuffer else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }

        return sampleBuffer
    }
}
