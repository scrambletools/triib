use std::fmt::Write as _;
use std::io::{self, Write as _};
use std::path::Path;
use std::sync::Arc;

use rustls::client::danger::{HandshakeSignatureValid, ServerCertVerified, ServerCertVerifier};
use rustls::crypto::{CryptoProvider, verify_tls13_signature};
use rustls::pki_types::pem::PemObject;
use rustls::pki_types::{CertificateDer, PrivateKeyDer, ServerName, UnixTime};
use rustls::server::danger::{ClientCertVerified, ClientCertVerifier};
use rustls::{
    ClientConfig, DigitallySignedStruct, DistinguishedName, ServerConfig, SignatureScheme,
};

/// What a computer or phone proves itself with, made once and kept.
pub struct Identity {
    certificate: CertificateDer<'static>,
    private: PrivateKeyDer<'static>,
}

impl Clone for Identity {
    fn clone(&self) -> Self {
        Self {
            certificate: self.certificate.clone(),
            private: self.private.clone_key(),
        }
    }
}

impl Identity {
    pub fn load_or_create(file: &Path) -> io::Result<Self> {
        match std::fs::read(file) {
            Ok(pem) => Self::read(&pem),
            Err(error) if error.kind() == io::ErrorKind::NotFound => {
                let pem = Self::make()?;
                if let Some(folder) = file.parent() {
                    std::fs::create_dir_all(folder)?;
                }
                let mut options = std::fs::OpenOptions::new();
                options.write(true).create_new(true);
                #[cfg(unix)]
                std::os::unix::fs::OpenOptionsExt::mode(&mut options, 0o600);
                let mut to = options.open(file)?;
                to.write_all(pem.as_bytes())?;
                to.sync_all()?;
                Self::read(pem.as_bytes())
            }
            Err(error) => Err(error),
        }
    }

    pub fn temporary() -> io::Result<Self> {
        Self::read(Self::make()?.as_bytes())
    }

    fn make() -> io::Result<String> {
        let made =
            rcgen::generate_simple_self_signed(["triib".to_owned()]).map_err(io::Error::other)?;
        Ok(made.cert.pem() + &made.signing_key.serialize_pem())
    }

    fn read(pem: &[u8]) -> io::Result<Self> {
        let bad = |error| io::Error::new(io::ErrorKind::InvalidData, format!("{error}"));
        Ok(Self {
            certificate: CertificateDer::from_pem_slice(pem).map_err(bad)?,
            private: PrivateKeyDer::from_pem_slice(pem).map_err(bad)?,
        })
    }

    /// What the other side remembers this one by.
    pub fn key(&self) -> String {
        key_of(&self.certificate)
    }

    pub(crate) fn server(&self) -> io::Result<Arc<ServerConfig>> {
        let (provider, any) = verifier();
        let mut config = ServerConfig::builder_with_provider(provider)
            .with_protocol_versions(&[&rustls::version::TLS13])
            .map_err(io::Error::other)?
            .with_client_cert_verifier(any)
            .with_single_cert(vec![self.certificate.clone()], self.private.clone_key())
            .map_err(io::Error::other)?;
        config.send_tls13_tickets = 0;
        Ok(Arc::new(config))
    }

    pub(crate) fn client(&self) -> io::Result<Arc<ClientConfig>> {
        let (provider, any) = verifier();
        let mut config = ClientConfig::builder_with_provider(provider)
            .with_protocol_versions(&[&rustls::version::TLS13])
            .map_err(io::Error::other)?
            .dangerous()
            .with_custom_certificate_verifier(any)
            .with_client_auth_cert(vec![self.certificate.clone()], self.private.clone_key())
            .map_err(io::Error::other)?;
        config.resumption = rustls::client::Resumption::disabled();
        Ok(Arc::new(config))
    }
}

pub(crate) fn key_of(certificate: &CertificateDer<'_>) -> String {
    hex(ring::digest::digest(&ring::digest::SHA256, certificate).as_ref())
}

pub(crate) fn hex(bytes: &[u8]) -> String {
    bytes.iter().fold(String::new(), |mut text, byte| {
        let _ = write!(text, "{byte:02x}");
        text
    })
}

#[allow(deprecated)]
fn verifier() -> (Arc<CryptoProvider>, Arc<AnyKey>) {
    let provider = Arc::new(rustls::crypto::ring::default_provider());
    (provider.clone(), Arc::new(AnyKey(provider)))
}

/// Takes any certificate whose key the other side proves it has; the caller compares that key with those it paired with.
#[derive(Debug)]
struct AnyKey(Arc<CryptoProvider>);

impl AnyKey {
    fn signed(
        &self,
        message: &[u8],
        certificate: &CertificateDer<'_>,
        signature: &DigitallySignedStruct,
    ) -> Result<HandshakeSignatureValid, rustls::Error> {
        let algorithms = &self.0.signature_verification_algorithms;
        verify_tls13_signature(message, certificate, signature, algorithms)
    }

    fn schemes(&self) -> Vec<SignatureScheme> {
        self.0.signature_verification_algorithms.supported_schemes()
    }
}

fn only_tls13() -> Result<HandshakeSignatureValid, rustls::Error> {
    Err(rustls::Error::General("only TLS 1.3".into()))
}

impl ServerCertVerifier for AnyKey {
    fn verify_server_cert(
        &self,
        _: &CertificateDer<'_>,
        _: &[CertificateDer<'_>],
        _: &ServerName<'_>,
        _: &[u8],
        _: UnixTime,
    ) -> Result<ServerCertVerified, rustls::Error> {
        Ok(ServerCertVerified::assertion())
    }

    fn verify_tls12_signature(
        &self,
        _: &[u8],
        _: &CertificateDer<'_>,
        _: &DigitallySignedStruct,
    ) -> Result<HandshakeSignatureValid, rustls::Error> {
        only_tls13()
    }

    fn verify_tls13_signature(
        &self,
        message: &[u8],
        certificate: &CertificateDer<'_>,
        signature: &DigitallySignedStruct,
    ) -> Result<HandshakeSignatureValid, rustls::Error> {
        self.signed(message, certificate, signature)
    }

    fn supported_verify_schemes(&self) -> Vec<SignatureScheme> {
        self.schemes()
    }
}

impl ClientCertVerifier for AnyKey {
    fn root_hint_subjects(&self) -> &[DistinguishedName] {
        &[]
    }

    fn verify_client_cert(
        &self,
        _: &CertificateDer<'_>,
        _: &[CertificateDer<'_>],
        _: UnixTime,
    ) -> Result<ClientCertVerified, rustls::Error> {
        Ok(ClientCertVerified::assertion())
    }

    fn verify_tls12_signature(
        &self,
        _: &[u8],
        _: &CertificateDer<'_>,
        _: &DigitallySignedStruct,
    ) -> Result<HandshakeSignatureValid, rustls::Error> {
        only_tls13()
    }

    fn verify_tls13_signature(
        &self,
        message: &[u8],
        certificate: &CertificateDer<'_>,
        signature: &DigitallySignedStruct,
    ) -> Result<HandshakeSignatureValid, rustls::Error> {
        self.signed(message, certificate, signature)
    }

    fn supported_verify_schemes(&self) -> Vec<SignatureScheme> {
        self.schemes()
    }
}
