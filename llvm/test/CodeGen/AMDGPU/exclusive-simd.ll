; RUN: llc -mtriple=amdgpu12.50-amd-amdhsa < %s 2> %t.err | FileCheck %s
; RUN: FileCheck -check-prefix=WARN %s < %t.err

; "amdgpu-exclusive-simd" makes a kernel run with one wave per SIMD and reserve
; the whole VGPR file. It requires at most one wave per SIMD in a work-group.

; WARN-NOT: warning: 'amdgpu-exclusive-simd' in 'exclusive'
; WARN: warning: 'amdgpu-exclusive-simd' in 'large_workgroup' is ignored: it requires a kernel without dynamic VGPRs and with at most one wave per SIMD in a work-group
; WARN: warning: 'amdgpu-exclusive-simd' in 'waves_per_eu' overrides 'amdgpu-waves-per-eu': the kernel runs with one wave per SIMD
; WARN-NOT: failed to meet occupancy target

; CHECK-LABEL: .amdhsa_kernel exclusive
; CHECK: .amdhsa_next_free_vgpr 1024
; CHECK-LABEL: .amdhsa_kernel large_workgroup
; CHECK: .amdhsa_next_free_vgpr 1{{$}}
; CHECK-LABEL: .amdhsa_kernel waves_per_eu
; CHECK: .amdhsa_next_free_vgpr 1024
define amdgpu_kernel void @exclusive(ptr addrspace(1) %p) #0 {
  store i32 0, ptr addrspace(1) %p
  ret void
}

define amdgpu_kernel void @large_workgroup(ptr addrspace(1) %p) #1 {
  store i32 0, ptr addrspace(1) %p
  ret void
}

define amdgpu_kernel void @waves_per_eu(ptr addrspace(1) %p) #2 {
  store i32 0, ptr addrspace(1) %p
  ret void
}

attributes #0 = { "amdgpu-exclusive-simd" "amdgpu-flat-work-group-size"="1,128" }
attributes #1 = { "amdgpu-exclusive-simd" "amdgpu-flat-work-group-size"="1,256" }
attributes #2 = { "amdgpu-exclusive-simd" "amdgpu-flat-work-group-size"="1,128" "amdgpu-waves-per-eu"="4,8" }
