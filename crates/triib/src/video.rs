//! Video streams: IEEE 1722's compressed, SDI and raw video, which the
//! network view draws on a map of their own, apart from audio and media
//! clocks.

use atdecc::descriptor::{StreamDescriptor, VideoClusterDescriptor};
use atdecc::model::EntityModel;
use atdecc::stream_format::{Cvf, FormatKind, StreamFormat};

/// Whether a stream input or output carries video: its current format is
/// video, or one it can take is, as `is_media_clock` tells a media clock.
pub fn is_video(stream: &StreamDescriptor<'_>) -> bool {
    stream.current_format.is_video() || stream.formats().any(StreamFormat::is_video)
}

/// The VIDEO_CLUSTER that sets an H.264 stream's picture size, which its format does not name.
pub fn size_cluster<'a>(
    model: &'a EntityModel,
    stream: &StreamDescriptor<'_>,
) -> Option<VideoClusterDescriptor<'a>> {
    matches!(stream.current_format.kind(), FormatKind::Cvf(Cvf::H264))
        .then(|| model.h264_cluster(stream.is_input(), stream.index))
        .flatten()
}

/// A picture size in words, such as "1920×1080".
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct PictureSize(pub (u16, u16));

impl std::fmt::Display for PictureSize {
    fn fmt(&self, formatter: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(formatter, "{}×{}", self.0.0, self.0.1)
    }
}
