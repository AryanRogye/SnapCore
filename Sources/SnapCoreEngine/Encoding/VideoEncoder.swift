//
//  VideoEncoder.swift
//  SnapCore
//
//  Created by Aryan Rogye on 12/16/26.
//

import VideoToolbox
import CoreMedia

public final class VideoEncoder {

    private var session: VTCompressionSession?

    public init() {}

    func startSession(with pixelBuffer: CVPixelBuffer) -> Bool {
        let status = VTCompressionSessionCreate(
            allocator: nil,
            width: Int32(CVPixelBufferGetWidth(pixelBuffer)),
            height: Int32(CVPixelBufferGetHeight(pixelBuffer)),
            codecType: kCMVideoCodecType_H264,
            encoderSpecification: nil,
            imageBufferAttributes: nil,
            compressedDataAllocator: nil,
            outputCallback: nil,
            refcon: nil,
            compressionSessionOut: &session
        )
        if status != noErr {
            print("Failed to create VTCompressionSession: \(status)")
            return false
        }

        guard let session else {
            print("Failed To create VTCompressionSession")
            return false
        }

        VTSessionSetProperty(
            session,
            key: kVTCompressionPropertyKey_RealTime,
            value: kCFBooleanTrue
        )

        VTSessionSetProperty(
            session,
            key: kVTCompressionPropertyKey_AllowFrameReordering,
            value: kCFBooleanFalse
        )

        VTSessionSetProperty(
            session,
            key: kVTCompressionPropertyKey_AverageBitRate,
            value: 5_000_000 as CFNumber
        )

        VTCompressionSessionPrepareToEncodeFrames(session)

        return true
    }

    public func encode(sampleBuffer: CMSampleBuffer, completionHandler: @escaping (Data, CMFormatDescription) -> Void) {
        guard let imageBuffer = sampleBuffer.imageBuffer else {
            return
        }
        if session == nil {
            /// start session will contain the error / print
            if !startSession(with: imageBuffer) {
                return
            }
        }
        /// This should most likely not be called we can unwrap it using ! but this is safer
        guard let session else {
            print("Cannot encode VTCompressionSession is not created")
            return
        }

        guard let imageBuffer = sampleBuffer.imageBuffer else {
            return
        }

        VTCompressionSessionEncodeFrame(
            session,
            imageBuffer: imageBuffer,
            presentationTimeStamp: sampleBuffer.presentationTimeStamp,
            duration: sampleBuffer.duration,
            frameProperties: nil,
            infoFlagsOut: nil
        ) { status, flags, encodedBuffer in
            guard status == noErr, let encodedBuffer else {
                return
            }

            guard let dataBuffer = encodedBuffer.dataBuffer else {
                return
            }

            let length = CMBlockBufferGetDataLength(dataBuffer)
            var data = Data(count: length)

            let status = data.withUnsafeMutableBytes { bytes in
                CMBlockBufferCopyDataBytes(
                    dataBuffer,
                    atOffset: 0,
                    dataLength: length,
                    destination: bytes.baseAddress!
                )
            }

            guard status == kCMBlockBufferNoErr else {
                return
            }

            guard let bufferDescription = encodedBuffer.formatDescription else {
                return
            }

            completionHandler(data, bufferDescription)
        }
    }
}
