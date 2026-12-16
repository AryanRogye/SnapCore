//
//  CMBlockBuffer+allocateAndCopy.swift
//  SnapCore
//
//  Created by Aryan Rogye on 12/16/26.
//

import CoreMedia

extension CMBlockBuffer {
    public static func allocateAndCopy(data: Data) throws -> CMBlockBuffer {
        var blockBuffer: CMBlockBuffer?

        /// Allocate CMBlockBuffer
        var status = CMBlockBufferCreateWithMemoryBlock(
            allocator: kCFAllocatorDefault,
            memoryBlock: nil,
            blockLength: data.count,
            blockAllocator: kCFAllocatorDefault,
            customBlockSource: nil,
            offsetToData: 0,
            dataLength: data.count,
            flags: 0,
            blockBufferOut: &blockBuffer
        )
        guard status == kCMBlockBufferNoErr, let blockBuffer else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }


        /// Copy NAL unit bytes into the buffer
        status = data.withUnsafeBytes { rawBuffer in
            guard let baseAddress = rawBuffer.baseAddress else {
                return kCMBlockBufferBadPointerParameterErr
            }
            return CMBlockBufferReplaceDataBytes(
                with: baseAddress,
                blockBuffer: blockBuffer,
                offsetIntoDestination: 0,
                dataLength: data.count
            )
        }
        guard status == kCMBlockBufferNoErr else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }

        return blockBuffer
    }
}
