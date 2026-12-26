@extends('layouts.auth.base')

@section('content')
    <div class="kt-card">
        <div class="kt-card-heading">
            <div class="kt-card-header">
                <h2 class="kt-card-title">
                    Halaman Reset Kata Sandi
                </h2>
            </div>
        </div>

        <div class="kt-card-content">
            <form id="reset-password-form" action="{{ route('password.store') }}" class="space-y-5" method="POST">
                @csrf

                <!-- Token Reset Password -->
                <input type="hidden" name="token" value="{{ $data['token'] }}">

                <!-- Email Address -->
                <div>
                    <label class="kt-label" for="email">Email</label>
                    <input type="email" name="email" id="email" class="kt-input w-full"
                        value="{{ old('email', $data['email']) }}" placeholder="Masukkan alamat email" required>
                    @error('email')
                        <span class="text-destructive mt-1 text-sm">{{ $message }}</span>
                    @enderror
                </div>

                <!-- New Password -->
                <div>
                    <label class="kt-label" for="password">Kata Sandi Baru</label>
                    <div class="relative" data-kt-toggle-password="true">
                        <input type="password" name="password" class="kt-input w-full pe-10"
                            placeholder="Masukkan kata sandi baru" required /><button
                            class="kt-btn kt-btn-icon kt-btn-ghost size-6 absolute inset-e-2 top-1/2 -translate-y-1/2"
                            data-kt-toggle-password-trigger="true" type="button">
                            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                stroke-linejoin="round" class="lucide lucide-eye kt-toggle-password-active:hidden"
                                aria-hidden="true">
                                <path
                                    d="M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0">
                                </path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg><svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                stroke-linejoin="round" class="lucide lucide-eye-off hidden kt-toggle-password-active:block"
                                aria-hidden="true">
                                <path
                                    d="M10.733 5.076a10.744 10.744 0 0 1 11.205 6.575 1 1 0 0 1 0 .696 10.747 10.747 0 0 1-1.444 2.49">
                                </path>
                                <path d="M14.084 14.158a3 3 0 0 1-4.242-4.242"></path>
                                <path
                                    d="M17.479 17.499a10.75 10.75 0 0 1-15.417-5.151 1 1 0 0 1 0-.696 10.75 10.75 0 0 1 4.446-5.143">
                                </path>
                                <path d="m2 2 20 20"></path>
                            </svg>
                        </button>
                    </div>
                    @error('password')
                        <span class="text-destructive mt-1 text-sm">{{ $message }}</span>
                    @enderror
                </div>

                <!-- Confirm New Password -->
                <div>
                    <label class="kt-label" for="password_confirmation">Konfirmasi Kata Sandi Baru</label>
                    <div class="relative" data-kt-toggle-password="true">
                        <input type="password" name="password_confirmation" class="kt-input w-full pe-10"
                            placeholder="Masukkan konfirmasi kata sandi baru" required /><button
                            class="kt-btn kt-btn-icon kt-btn-ghost size-6 absolute inset-e-2 top-1/2 -translate-y-1/2"
                            data-kt-toggle-password-trigger="true" type="button">
                            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                stroke-linejoin="round" class="lucide lucide-eye kt-toggle-password-active:hidden"
                                aria-hidden="true">
                                <path
                                    d="M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0">
                                </path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg><svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                stroke-linejoin="round" class="lucide lucide-eye-off hidden kt-toggle-password-active:block"
                                aria-hidden="true">
                                <path
                                    d="M10.733 5.076a10.744 10.744 0 0 1 11.205 6.575 1 1 0 0 1 0 .696 10.747 10.747 0 0 1-1.444 2.49">
                                </path>
                                <path d="M14.084 14.158a3 3 0 0 1-4.242-4.242"></path>
                                <path
                                    d="M17.479 17.499a10.75 10.75 0 0 1-15.417-5.151 1 1 0 0 1 0-.696 10.75 10.75 0 0 1 4.446-5.143">
                                </path>
                                <path d="m2 2 20 20"></path>
                            </svg>
                        </button>
                    </div>
                </div>

                <!-- ReCAPTCHA v3 -->
                <input type="hidden" name="g-recaptcha-response" id="g-recaptcha-response">

                <button type="submit" class="kt-btn kt-btn-primary">Reset</button>
            </form>
        </div>
    </div>
@endsection

@push('scripts')
    @if (\App\Rules\RecaptchaRule::isEnabled())
        <script
            src="https://www.google.com/recaptcha/api.js?render={{ config('services.recaptcha.site_key') }}">
        </script>
    @endif

    <script>
        document.getElementById('reset-password-form').addEventListener('submit', function(e) {
            e.preventDefault();

            Swal.fire({
                    title: 'Konfirmasi',
                    text: 'Lanjutkan mereset kata sandi Anda?',
                    icon: 'question',
                    showCancelButton: true,
                    confirmButtonText: 'Lanjutkan',
                    cancelButtonText: 'Batal',
                    reverseButtons: true,
                    confirmButtonColor: '#3b82f6', // Blue-500
                    cancelButtonColor: '#6b7280', // Gray-500
                })
                .then((result) => {
                    if (result.isConfirmed) {
                        Swal.fire({
                            title: 'Memproses...',
                            text: 'Sedang mereset kata sandi Anda',
                            allowOutsideClick: false,
                            allowEscapeKey: false,
                            didOpen: () => {
                                Swal.showLoading();
                            }
                        });

                        const form = this;
                        const siteKey =
                            '{{ \App\Rules\RecaptchaRule::isEnabled() ? config('services.recaptcha.site_key') : '' }}';

                        const submitForm = () => {
                            if (typeof grecaptcha !== 'undefined' && siteKey) {
                                grecaptcha.ready(function() {
                                    grecaptcha.execute(siteKey, {
                                        action: 'reset_password'
                                    }).then(function(token) {
                                        document.getElementById('g-recaptcha-response')
                                            .value = token;
                                        form.submit();
                                    }).catch(function() {
                                        form.submit();
                                    });
                                });
                            } else {
                                form.submit();
                            }
                        };

                        setTimeout(submitForm, 300);
                    }
                });
        });
    </script>
@endpush
